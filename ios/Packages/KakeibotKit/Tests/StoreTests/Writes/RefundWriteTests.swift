import Core
import Foundation
import Store
import Testing

struct RefundWriteTests {
    @Test
    func addsRefundToWalletWhenReceived() async throws {
        let setup = try await Setup()
        let entry = try await setup.addExpense(20000, refund: 15000)
        let before = try await setup.balance()

        try await setup.receive(entry)
        let after = try await setup.balance()
        let saved = try await setup.entry(entry.id)

        #expect(before == setup.wallet.initialBalance - 20000)
        #expect(after == setup.wallet.initialBalance - 5000)
        #expect(saved?.refundDate == setup.day)
        #expect(saved?.pendingRefund == 0)
    }

    @Test
    func receivesOnlyOnce() async throws {
        let setup = try await Setup()
        let entry = try await setup.addExpense(20000, refund: 15000)
        try await setup.receive(entry)

        await #expect(throws: AppDatabase.RefundWriteError.nothingToReceive) {
            try await setup.receive(entry)
        }
    }

    @Test
    func waitsAgainWhenAdjustmentIsDeleted() async throws {
        let setup = try await Setup()
        let entry = try await setup.addExpense(20000, refund: 15000)
        let adjustment = try await setup.receive(entry)

        let deletion = try #require(
            try await setup.database.deleteAdjustment(adjustment.id, at: setup.now)
        )

        let waiting = try await setup.entry(entry.id)
        try await setup.database.restore(deletion, at: setup.now)
        let restored = try await setup.entry(entry.id)

        #expect(waiting?.refundDate == nil)
        #expect(waiting?.pendingRefund == 15000)
        #expect(restored?.refundDate == setup.day)
    }

    @Test
    func waitsAgainWhenReceivingWalletIsDeleted() async throws {
        let setup = try await Setup()
        let entry = try await setup.addExpense(20000, refund: 15000)
        let options = try await setup.database.entryOptions()
        let other = try #require(options.wallets.last)

        try await setup.database.receiveRefund(
            of: entry.id,
            to: other.id,
            on: setup.day,
            at: setup.now
        )

        let deletion = try await setup.database.deleteWallet(other.id, at: setup.now)
        let waiting = try await setup.entry(entry.id)
        try await setup.database.restore(deletion, at: setup.now)
        let restored = try await setup.entry(entry.id)

        #expect(other.id != setup.wallet.id)
        #expect(waiting?.pendingRefund == 15000)
        #expect(restored?.refundDate == setup.day)
    }

    @Test
    func followsChangedRefundAmount() async throws {
        let setup = try await Setup()
        let entry = try await setup.addExpense(20000, refund: 15000)
        try await setup.receive(entry)

        try await setup.change(entry.id, refund: 12000)
        let changed = try await setup.database.refunds(of: [entry.id])
        try await setup.change(entry.id, refund: 0)
        let cleared = try await setup.database.refunds(of: [entry.id])
        let saved = try await setup.entry(entry.id)

        #expect(changed.map(\.amount) == [12000])
        #expect(cleared.isEmpty)
        #expect(saved?.refundDate == nil)
    }

    @Test
    func deletesAndRestoresWithEntry() async throws {
        let setup = try await Setup()
        let entry = try await setup.addExpense(20000, refund: 15000)
        try await setup.receive(entry)
        let refunds = try await setup.database.refunds(of: [entry.id])

        let deleted = try await setup.database.deleteEntries([entry.id], at: setup.now)
        let without = try await setup.balance()
        try await setup.database.restoreEntries(deleted, refunds: refunds, at: setup.now)
        let restored = try await setup.balance()

        #expect(without == setup.wallet.initialBalance)
        #expect(restored == setup.wallet.initialBalance - 5000)
    }

    @Test
    func restoresRefundClearedByEdit() async throws {
        let setup = try await Setup()
        let entry = try await setup.addExpense(20000, refund: 15000)
        try await setup.receive(entry)
        let previous = try #require(try await setup.entry(entry.id))
        let refunds = try await setup.database.refunds(of: [entry.id])

        try await setup.change(entry.id, refund: 0)
        try await setup.database.restoreEntry(previous, refunds: refunds, at: setup.now)
        let restored = try await setup.balance()

        #expect(restored == setup.wallet.initialBalance - 5000)
    }
}

private extension RefundWriteTests {
    struct Setup {
        let database: AppDatabase
        let wallet: Wallet
        let category: EntryCategory.ID
        let day: LocalDate
        let now = Date(timeIntervalSince1970: 1_791_000_000)
    }
}

private extension RefundWriteTests.Setup {
    init() async throws {
        let database = try AppDatabase.inMemory()
        try database.insertDefaultsIfEmpty(at: Date(timeIntervalSince1970: 1_791_000_000))
        let options = try await database.entryOptions()
        let wallet = try #require(options.wallets.first)
        let category = try #require(options.expenseCategories.first?.id)
        let day = try #require(LocalDate("2026-10-12"))

        self.init(
            database: database,
            wallet: wallet,
            category: category,
            day: day
        )
    }

    func addExpense(
        _ amount: Int,
        refund: Int
    ) async throws -> Entry {
        let draft = EntryDraft(
            type: .expense,
            amount: amount,
            date: day,
            categoryId: category,
            walletId: wallet.id,
            refundAmount: refund
        )

        return try await database.saveEntry(draft, at: now)
    }

    @discardableResult
    func receive(_ entry: Entry) async throws -> Adjustment {
        try await database.receiveRefund(of: entry.id, to: wallet.id, on: day, at: now)
    }

    func change(
        _ id: Entry.ID,
        refund: Int
    ) async throws {
        let saved = try #require(try await entry(id))
        var draft = EntryDraft(saved)
        draft.refundAmount = refund
        try await database.saveEntry(draft, editing: id, at: now)
    }

    func entry(_ id: Entry.ID) async throws -> Entry? {
        try await database.entry(id)
    }

    func balance() async throws -> Int {
        let list = try await database.entryList()
        return wallet.balance(with: list.entries, adjustments: list.adjustments)
    }
}
