import Core
import FeatureModels
import Features
import Foundation
import Store
import Testing

@MainActor
struct AssetsRefundModelTests {
    @Test
    func listsPendingRefundsOutsideTotal() async throws {
        let setup = try await AssetsModelTests.Setup()
        try await setup.saveRefund()
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)

        await model.load()

        #expect(model.output.pendingRefunds.map(\.amount) == [5000])
        #expect(model.output.pendingRefundTotal == 15000)
        #expect(model.output.rows.first?.balance == -20000)
    }

    @Test
    func addsReceivedRefundToChosenWallet() async throws {
        let setup = try await AssetsModelTests.Setup()
        try await setup.saveRefund()
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let row = try #require(model.output.pendingRefunds.first)
        let refund = model.refundModel(for: row)

        refund.state.fields.walletId = setup.bank
        await refund.flow.save().value
        await model.load()
        let list = try await setup.database.entryList()

        #expect(refund.output.amount == 15000)
        #expect(refund.flow.state.outcome.value?.closes == true)
        #expect(model.output.pendingRefunds.isEmpty)
        #expect(list.adjustments.map(\.walletId) == [setup.bank])
        #expect(list.adjustments.map(\.amount) == [15000])
        #expect(list.days.map(\.expenseTotal) == [5000])
        #expect(list.days.map(\.incomeTotal) == [0])
    }

    @Test
    func rejectsFutureDate() async throws {
        let setup = try await AssetsModelTests.Setup()
        try await setup.saveRefund()
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let row = try #require(model.output.pendingRefunds.first)
        let refund = model.refundModel(for: row)
        let canSaveToday = refund.flow.output.canSave

        refund.state.fields.date = setup.today.adding(days: 1)

        #expect(canSaveToday)
        #expect(!refund.flow.output.canSave)
        #expect(refund.output.problem == "今日までの日を選んでください")
    }

    @Test
    func leavesOutEntriesNotPaidYet() async throws {
        let setup = try await AssetsModelTests.Setup()
        try await setup.saveRefund(on: setup.today.adding(days: 1))
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)

        await model.load()

        #expect(model.output.pendingRefunds.isEmpty)
    }

    @Test
    func needsWalletToReceive() async throws {
        let setup = try await AssetsModelTests.Setup()
        try await setup.saveRefund()
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let row = try #require(model.output.pendingRefunds.first)

        let refund = AssetsRefundModel(
            parts: .system(setup.database),
            row: row,
            wallets: [],
            today: setup.today
        )

        #expect(refund.output.problem == "入れる口座がありません")
        #expect(!refund.flow.output.canSave)
    }
}

private extension AssetsModelTests.Setup {
    func saveRefund(on date: LocalDate? = nil) async throws {
        let date = try #require(date ?? LocalDate("2026-10-10"))

        let draft = EntryDraft(
            type: .expense,
            amount: 20000,
            date: date,
            categoryId: food,
            walletId: cash,
            refundAmount: 15000
        )

        try await database.saveEntry(draft, at: Date())
    }
}
