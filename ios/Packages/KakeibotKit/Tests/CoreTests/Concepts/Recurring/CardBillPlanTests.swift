import Core
import Foundation
import Testing

struct CardBillPlanTests {
    @Test
    func subtractsPlannedCostsOfSourceThroughBillDate() throws {
        let now = Date(timeIntervalSince1970: 1_791_000_000)
        let today = try #require(LocalDate("2026-10-20"))
        let bank = Self.wallet(.bank, balance: 500_000, at: now)
        let saving = Self.wallet(.bank, balance: 0, at: now)
        let card = Self.wallet(.card, balance: 0, at: now)

        let recurrings = try [
            Self.plan(.transfer, wallet: bank.id, to: card.id, amount: 200_000, day: 28),
            Self.plan(.expense, wallet: bank.id, amount: 130_000, day: 28),
            Self.plan(.transfer, wallet: bank.id, to: saving.id, amount: 20000, day: 25, fee: 110),
            Self.plan(.expense, wallet: bank.id, amount: 5000, day: 29),
            Self.plan(.expense, wallet: saving.id, amount: 7000, day: 22)
        ]

        let upcoming = CardBill.upcoming(
            recurrings: recurrings,
            wallets: [bank, saving, card],
            entries: [],
            valuations: [],
            adjustments: [],
            after: today
        )

        #expect(upcoming.map(\.balanceBefore) == [349_890])
        #expect(upcoming.map(\.balanceAfter) == [149_890])
    }

    @Test
    func addsPlannedIncomeOnlyBeforeBillDate() throws {
        let now = Date(timeIntervalSince1970: 1_791_000_000)
        let today = try #require(LocalDate("2026-10-20"))
        let bank = Self.wallet(.bank, balance: 100_000, at: now)
        let saving = Self.wallet(.bank, balance: 90000, at: now)
        let card = Self.wallet(.card, balance: 0, at: now)

        let recurrings = try [
            Self.plan(.transfer, wallet: bank.id, to: card.id, amount: 30000, day: 27),
            Self.plan(.income, wallet: bank.id, amount: 280_000, day: 23),
            Self.plan(.transfer, wallet: saving.id, to: bank.id, amount: 40000, day: 26),
            Self.plan(.income, wallet: bank.id, amount: 50000, day: 27)
        ]

        let upcoming = CardBill.upcoming(
            recurrings: recurrings,
            wallets: [bank, saving, card],
            entries: [],
            valuations: [],
            adjustments: [],
            after: today
        )

        #expect(upcoming.map(\.balanceBefore) == [420_000])
    }

    @Test
    func countsRecordedPlanOnlyOnce() throws {
        let now = Date(timeIntervalSince1970: 1_791_000_000)
        let today = try #require(LocalDate("2026-10-20"))
        let paidOn = try #require(LocalDate("2026-10-21"))
        let bank = Self.wallet(.bank, balance: 100_000, at: now)
        let card = Self.wallet(.card, balance: 0, at: now)
        let rent = try Self.plan(.expense, wallet: bank.id, amount: 30000, day: 21)

        let entry = Entry(
            type: .expense,
            amount: 30000,
            date: paidOn,
            categoryId: nil,
            walletId: bank.id,
            recurringId: rent.id,
            recurringDate: paidOn,
            createdAt: now,
            updatedAt: now
        )

        let upcoming = try CardBill.upcoming(
            recurrings: [
                Self.plan(.transfer, wallet: bank.id, to: card.id, amount: 30000, day: 27),
                rent
            ],
            wallets: [bank, card],
            entries: [entry],
            valuations: [],
            adjustments: [],
            after: today
        )

        #expect(upcoming.map(\.balanceBefore) == [70000])
    }
}

private extension CardBillPlanTests {
    static func plan(
        _ type: Entry.Kind,
        wallet: Wallet.ID,
        to destination: Wallet.ID? = nil,
        amount: Int,
        day: Int,
        fee: Int? = nil
    ) throws -> Recurring {
        let now = Date(timeIntervalSince1970: 1_791_000_000)
        let start = try #require(LocalDate("2026-01-01"))

        return Recurring(
            type: type,
            amount: amount,
            categoryId: nil,
            walletId: wallet,
            toWalletId: destination,
            frequency: .monthly,
            day: day,
            fee: fee,
            startDate: start,
            createdAt: now,
            updatedAt: now
        )
    }

    static func wallet(
        _ kind: Wallet.Kind,
        balance: Int,
        at now: Date
    ) -> Wallet {
        Wallet(
            name: "\(kind)",
            kind: kind,
            iconId: Icon.ID(),
            initialBalance: balance,
            sortOrder: 0,
            createdAt: now,
            updatedAt: now
        )
    }
}
