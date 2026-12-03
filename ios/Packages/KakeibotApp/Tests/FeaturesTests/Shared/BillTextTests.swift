import Core
@testable import FeatureModels
@testable import Features
import Foundation
import SwiftUI
import Testing

struct BillTextTests {
    @Test(arguments: [
        ("2026-10-20", "今日"),
        ("2026-10-21", "明日"),
        ("2026-10-22", "あと 2 日"),
        ("2026-11-10", "あと 21 日")
    ])
    func namesDaysUntilBill(text: String, expected: String) throws {
        let today = try #require(LocalDate("2026-10-20"))
        let date = try #require(LocalDate(text))
        let days = BillText.days(until: date, today: today)
        #expect(days == expected)
    }

    @Test
    func namesShortageWithBalance() {
        let text = BillText.shortage(1200)
        #expect(text == "残高が ¥1,200 足りません")
    }

    @Test(arguments: [
        ("みずほ銀行", "みずほ銀行から"),
        (nil, "口座から")
    ] as [(String?, String)])
    func namesSourceWallet(name: String?, expected: String) {
        let text = BillText.source(name)
        #expect(text == expected)
    }

    @Test(arguments: [
        (459_600, "¥459,600 → ¥408,800"),
        (49600, "残高が ¥1,200 足りません")
    ])
    func showsBalanceOrShortage(before: Int, expected: String) throws {
        let bill = try Self.bill(amount: 50800, balanceBefore: before)
        let text = BillText.balance(bill)
        #expect(text == expected)
    }

    @Test
    func keepsBalanceOfOpenBillWithoutShortage() throws {
        let bill = try Self.bill(amount: 50800, balanceBefore: 49600, isOpen: true)
        let text = BillText.balance(bill)
        #expect(text == "¥49,600 → −¥1,200")
    }

    @Test
    func namesPage() throws {
        let month = try #require(YearMonth("2026-11"))
        #expect(BillText.page(month) == "11月払い")
    }

    @Test
    func notesOnlyPageInHeader() throws {
        let november = try #require(YearMonth("2026-11"))
        let december = try #require(YearMonth("2026-12"))
        let bill = try Self.bill(amount: 74000, balanceBefore: 0)
        let only = BillPage(month: november, bills: [bill])
        let next = BillPage(month: december, bills: [bill])

        #expect(BillText.note(of: [only]) == "11月払い ¥74,000")
        #expect(BillText.note(of: [only, next]) == nil)
        #expect(BillText.note(of: []) == nil)
    }

    @Test(arguments: [
        ([false, false], "2 件"),
        ([true, false], "2 件 · 1 件は見込み"),
        ([true, true], "2 件 · すべて見込み")
    ])
    func countsBillsAndEstimates(opens: [Bool], expected: String) throws {
        let month = try #require(YearMonth("2026-11"))
        let bills = try opens.map { isOpen in
            try Self.bill(amount: 1000, balanceBefore: 0, isOpen: isOpen)
        }
        let page = BillPage(month: month, bills: bills)
        #expect(BillText.count(of: page) == expected)
    }

    @Test
    func namesEstimateWithClosingDate() throws {
        let bill = try Self.bill(amount: 12400, balanceBefore: 0, closingDay: 31)
        #expect(BillText.estimate(of: bill) == "見込み · 9/30 締め")
    }

    @Test
    func namesEstimateWithoutClosingDate() throws {
        let bill = try Self.bill(amount: 12400, balanceBefore: 0)
        #expect(BillText.estimate(of: bill) == "見込み")
    }

    @Test(arguments: [
        (50800, 203_200, 0.25),
        (50800, 49600, 1),
        (50800, 0, 1)
    ])
    func sharesBalanceUpToWhole(amount: Int, before: Int, expected: Double) throws {
        let bill = try Self.bill(amount: amount, balanceBefore: before)
        let share = BillRow<EmptyView>.share(of: bill)
        #expect(share == expected)
    }

    @Test(arguments: [
        (3200, 312_000, 9),
        (84000, 196_000, 6),
        (98000, 101_000, 1),
        (50800, 49600, 0),
        (50800, 0, 0)
    ])
    func keepsAtLeastOnePipOnEachSide(amount: Int, before: Int, expected: Int) throws {
        let bill = try Self.bill(amount: amount, balanceBefore: before)
        #expect(BillRow<EmptyView>.keptPips(of: bill) == expected)
    }
}

private extension BillTextTests {
    static func bill(
        amount: Int,
        balanceBefore: Int,
        isOpen: Bool = false,
        closingDay: Int? = nil
    ) throws -> CardBill {
        let now = Date(timeIntervalSince1970: 1_791_000_000)
        let date = try #require(LocalDate("2026-10-26"))

        let recurring = Recurring(
            type: .transfer,
            amount: amount,
            categoryId: nil,
            walletId: Wallet.ID(),
            toWalletId: Wallet.ID(),
            frequency: .monthly,
            day: 26,
            closingDay: closingDay,
            startDate: date,
            createdAt: now,
            updatedAt: now
        )

        return CardBill(
            recurring: recurring,
            date: date,
            amount: amount,
            balanceBefore: balanceBefore,
            isOpen: isOpen
        )
    }
}
