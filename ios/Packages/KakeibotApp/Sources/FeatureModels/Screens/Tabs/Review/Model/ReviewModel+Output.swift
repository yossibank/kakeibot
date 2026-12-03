import Core
import Foundation
import Observation
import Store

public extension ReviewModel {
    @MainActor
    final class Output {
        let input: Input
        let state: State
        let summaries = DerivedTable<ClosedRange<LocalDate>, ReviewSummary>()
        let moveLists = DerivedTable<ClosedRange<LocalDate>, [Move]>()
        let upcomingTotals = DerivedTable<ClosedRange<LocalDate>, Int>()
        let closingContents = DerivedTable<ClosingKey, ReviewClosing.Content>()

        init(
            input: Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }

    struct FactorKey: Hashable, Sendable {
        let categoryId: EntryCategory.ID
        let memo: String?
        let range: ClosedRange<LocalDate>
    }
}

public extension ReviewModel.Output {
    var period: ReviewPeriod {
        let current = ReviewPeriod(
            scale: input.scale,
            containing: input.today,
            monthStartDay: input.monthStartDay,
            weekStart: input.weekStart
        )

        return current.adding(state.cursor.offset)
    }

    var canMoveForward: Bool {
        state.cursor.offset < 0
    }

    var isCurrentPeriod: Bool {
        state.cursor.isCurrent
    }

    var summary: ReviewSummary {
        summary(in: period.range)
    }

    var balanceTrend: ReviewBalanceTrend {
        ReviewBalanceTrend(entries: entries, period: period)
    }

    var previousSummary: ReviewSummary {
        summary(in: period.comparisonRange(today: input.today))
    }

    var isComparingPartially: Bool {
        period.range.contains(input.today)
    }

    var hasPreviousEntries: Bool {
        let range = period.comparisonRange(today: input.today)
        return entries.contains { range.contains($0.date) }
    }

    var total: Int {
        total(of: input.kind)
    }

    var change: Int {
        change(of: input.kind)
    }

    var stampTallies: [StampBook.Tally] {
        input.stampBook?.tallies(in: period.range) ?? []
    }

    var entryType: Entry.Kind? {
        input.kind.entryType
    }

    func total(of kind: ReviewKind) -> Int {
        total(of: kind, in: summary)
    }

    func recurringId(of id: Entry.ID) -> Recurring.ID? {
        entries.first { $0.id == id }?.recurringId
    }

    func change(of kind: ReviewKind) -> Int {
        total(of: kind) - total(of: kind, in: previousSummary)
    }

    func rows(for share: ReviewModel.Share) -> [EntryRowItem] {
        switch share.id {
        case let .move(key):
            return moveRows(to: key.walletId)
        case let .factor(key):
            return factorRows(of: key)
        case let .month(key):
            return monthRows(of: key)
        case .category, .wallet, .recurring:
            break
        }

        guard
            let list = input.list.value,
            let type = entryType
        else {
            return []
        }

        return entries
            .filter { entry in
                entry.type == type
                    && period.range.contains(entry.date)
                    && share.id.contains(entry)
            }
            .sorted { $0.date > $1.date }
            .map { entry in
                EntryRowItem.dated(entry, in: list)
            }
    }

    func stampDays(of tally: StampBook.Tally) -> [LocalDate] {
        input.stampBook?.days(of: tally, in: period.range) ?? []
    }

    func day(on date: LocalDate) -> EntryDay? {
        input.list.value?.days.first { $0.date == date }
    }

    func canMove(by count: Int) -> Bool {
        state.cursor.canMove(by: count)
    }

    func entryCount(in range: ClosedRange<LocalDate>) -> Int {
        entries.count { range.contains($0.date) && $0.type != .transfer }
    }

    func goalShare(of item: ReviewGoalItem) -> ReviewModel.Share? {
        guard let id = item.goal.categoryId else {
            return nil
        }

        return factorShare(
            categoryId: id,
            memo: item.goal.memo,
            name: item.name
        )
    }

    func whyShare(
        of row: ReviewClosing.CompareRow,
        why: ReviewCompare.Why
    ) -> ReviewModel.Share? {
        let name = why.memo.map { "\(row.name) · \($0)" } ?? row.name

        return factorShare(
            categoryId: row.id,
            memo: why.memo,
            name: name
        )
    }

    internal func factorRows(of key: ReviewModel.FactorKey) -> [EntryRowItem] {
        guard let list = input.list.value else {
            return []
        }

        return factorEntries(of: key)
            .sorted { $0.date > $1.date }
            .map { entry in
                EntryRowItem.dated(entry, in: list)
            }
    }
}

extension ReviewModel.Output {
    var entries: [Entry] {
        input.list.value?.entries ?? []
    }

    func factorShare(
        categoryId: EntryCategory.ID,
        memo: String?,
        name: String
    ) -> ReviewModel.Share? {
        guard
            let list = input.list.value,
            let category = list.categories[categoryId]
        else {
            return nil
        }

        let key = ReviewModel.FactorKey(categoryId: categoryId, memo: memo, range: period.range)
        let amount = factorEntries(of: key).reduce(0) { $0 + $1.amount }

        return ReviewModel.Share(
            id: .factor(key),
            name: name,
            icon: list.icons[category.iconId],
            amount: amount,
            ratio: 0,
            usage: nil
        )
    }

    func factorEntries(of key: ReviewModel.FactorKey) -> [Entry] {
        entries.filter { entry in
            let isMemo = key.memo.map { ReviewGoal.normalizedMemo(entry.memo) == $0 } ?? true

            return entry.type == .expense
                && key.range.contains(entry.date)
                && entry.categoryId == key.categoryId
                && isMemo
        }
    }
}

private extension ReviewModel.Output {
    func summary(in range: ClosedRange<LocalDate>) -> ReviewSummary {
        summaries.value(for: range) {
            ReviewSummary(entries: entries, in: range)
        }
    }

    func total(
        of kind: ReviewKind,
        in summary: ReviewSummary
    ) -> Int {
        switch kind {
        case .expense: summary.expense.total
        case .income: summary.income.total
        case .balance: summary.balance
        }
    }
}
