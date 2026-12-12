import Core
import Foundation
import Testing

struct EntryRefundTests {
    @Test
    func countsOnlyOwnShareInTotals() throws {
        let entry = try Self.entry(refundAmount: 15000)
        let range = entry.date...entry.date

        let day = EntryDay(date: entry.date, entries: [entry])
        let summary = ReviewSummary(entries: [entry], in: range)

        #expect(day.expenseTotal == 5000)
        #expect(summary.expense.total == 5000)
        #expect(summary.expense.byWallet[entry.walletId] == 5000)
    }

    @Test
    func stopsWaitingOnceReceived() throws {
        var entry = try Self.entry(refundAmount: 15000)
        let waiting = entry.pendingRefund

        entry.refundDate = entry.date

        #expect(waiting == 15000)
        #expect(entry.pendingRefund == 0)
        #expect(entry.ownAmount == 5000)
    }

    @Test(arguments: [(-1, true), (0, false), (20000, false), (20001, true)])
    func limitsRefundToAmount(
        refundAmount: Int,
        isProblem: Bool
    ) throws {
        var draft = try EntryDraft(Self.entry())
        draft.refundAmount = refundAmount

        #expect(draft.problems == (isProblem ? [.refundOutOfRange] : []))
    }

    @Test
    func rejectsRefundOutsideExpense() throws {
        var draft = try EntryDraft(Self.entry(refundAmount: 15000))
        draft.type = .income

        #expect(draft.problems == [.refundOnNonExpense])
    }

    @Test
    func keepsRefundWhenDraftDoesNotSetIt() throws {
        let original = try Self.entry(refundAmount: 15000)
        var draft = EntryDraft(original)
        draft.refundAmount = nil

        let kept = try draft.applied(to: original, at: Date())
        draft.amount = 10000
        let limited = try draft.applied(to: original, at: Date())
        draft.type = .income
        let income = try draft.applied(to: original, at: Date())

        #expect(kept.refundAmount == 15000)
        #expect(limited.refundAmount == 10000)
        #expect(income.refundAmount == 0)
    }

    @Test
    func clearsDateWithoutRefund() throws {
        var original = try Self.entry(refundAmount: 15000)
        original.refundDate = original.date
        var draft = EntryDraft(original)
        draft.refundAmount = 0

        let updated = try draft.applied(to: original, at: Date())

        #expect(updated.refundDate == nil)
    }
}

private extension EntryRefundTests {
    static func entry(refundAmount: Int = 0) throws -> Entry {
        let date = try #require(LocalDate("2026-10-12"))

        return Entry(
            type: .expense,
            amount: 20000,
            date: date,
            categoryId: EntryCategory.ID(),
            walletId: Wallet.ID(),
            refundAmount: refundAmount,
            createdAt: Date(),
            updatedAt: Date()
        )
    }
}
