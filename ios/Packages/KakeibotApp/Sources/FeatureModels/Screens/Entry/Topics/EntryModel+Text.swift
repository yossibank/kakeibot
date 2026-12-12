import Core
import Foundation
import Store

public extension EntryModel {
    struct NoteLine: Equatable {
        public let title: String
        public let value: String
    }
}

public extension EntryModel {
    static func dateText(
        for date: LocalDate,
        today: LocalDate
    ) -> String {
        let text = weekdayText(for: date, today: today)

        switch date {
        case today: return "今日 \(text)"
        case today.adding(days: -1): return "昨日 \(text)"
        default: return text
        }
    }

    static func keypadDateText(
        for date: LocalDate,
        today: LocalDate
    ) -> String {
        date == today ? "今日" : weekdayText(for: date, today: today)
    }

    static func shortDateText(
        for date: LocalDate,
        today: LocalDate
    ) -> String {
        switch date {
        case today: "今日"
        case today.adding(days: -1): "昨日"
        default: PeriodText.day(date, today: today)
        }
    }

    static func dateTitle(
        for date: LocalDate,
        today: LocalDate
    ) -> String {
        let days = date.days(until: today)

        switch days {
        case 0, 1: return "日付"
        case 2...: return "日付・\(days)日前"
        default: return "日付・\(-days)日後"
        }
    }
}

private extension EntryModel {
    static func weekdayText(
        for date: LocalDate,
        today: LocalDate
    ) -> String {
        "\(PeriodText.day(date, today: today))（\(date.weekday.shortName)）"
    }
}

public extension EntryModel.Output {
    var memoPrompt: String {
        switch state.fields.type {
        case .expense: "店名や買ったもの"
        case .income: "どこから入ったか"
        case .transfer: "何のための移動か"
        }
    }

    var memoHint: String {
        switch state.fields.type {
        case .expense: "店名など"
        case .income: "入金元など"
        case .transfer: "用途など"
        }
    }

    var memoSuggestions: [String] {
        EntryModel.suggestionsOrRecent(
            from: input.recentMemos,
            readings: input.readings,
            for: state.fields.memo,
            limit: EntryModel.memoSuggestionLimit
        )
    }

    var typeName: String {
        state.fields.type.name
    }

    var deckTitle: String {
        switch state.presented.screen.deck {
        case .category: "カテゴリを選ぶ"
        case .transfer: "振替の中身を選ぶ"
        case .amount: "金額を入れる"
        case .fee: "手数料を入れる"
        case .wallet(.source): "\(walletTitle)を選ぶ"
        case .wallet(.destination): "\(EntryModel.destinationTitle)を選ぶ"
        case .date: "日付を選ぶ"
        }
    }

    var budgetUsage: BudgetUsage? {
        guard state.fields.type == .expense else {
            return nil
        }

        return currentMonth.budgetUsage
    }

    var budgetUsageAfterSave: BudgetUsage? {
        guard let usage = budgetUsage else {
            return nil
        }

        let totals = monthTotals { $0.type == .expense }

        return BudgetUsage(
            budget: usage.baseBudget,
            carryover: usage.carryover,
            spent: usage.spent - totals.current + totals.after,
            today: input.today,
            periodEnd: monthOverview.period.upperBound
        )
    }

    var budgetNote: EntryModel.NoteLine? {
        guard
            let usage = budgetUsage,
            let after = budgetUsageAfterSave
        else {
            return nil
        }

        guard after.spent != usage.spent else {
            return EntryModel.NoteLine(
                title: usage.remainingTitle,
                value: usage.remainingAmountText
            )
        }

        let title = usage.isOver ? "予算オーバー" : "今月あと"

        let label = switch (usage.isOver, after.isOver) {
        case (false, true): "オーバー "
        case (true, false): "あと "
        default: ""
        }

        let value = "\(usage.remainingAmountText) → \(label)\(after.remainingAmountText)"

        return EntryModel.NoteLine(title: title, value: value)
    }

    var budgetText: String? {
        budgetNote.map { "\($0.title) \($0.value)" }
    }

    var monthTotalText: String? {
        let type = state.fields.type

        guard
            type != .transfer,
            budgetUsage == nil
        else {
            return nil
        }

        let categoryId = state.category.id

        let totals = monthTotals { entry in
            entry.type == type && (categoryId == nil || entry.categoryId == categoryId)
        }

        let title = "今月の\(selectedCategory?.name ?? typeName)"

        guard totals.after != totals.current else {
            return "\(title) \(Yen.text(totals.current))"
        }

        return "\(title) \(Yen.text(totals.current)) → \(Yen.text(totals.after))"
    }

    var monthOverview: MonthOverview {
        currentMonth.overview
    }

    var saveTitle: String {
        guard !isEditing else {
            return saveAction
        }

        guard amount > 0 else {
            return "金額を入れてください"
        }

        if state.fields.type == .transfer,
           state.payment.toWalletId == nil {
            return "\(EntryModel.destinationTitle)を選んでください"
        }

        return saveAction
    }

    func quickDate(today: LocalDate) -> LocalDate {
        state.payment.date == today ? today.adding(days: -1) : today
    }
}

extension EntryModel.Output {
    struct MonthSummary {
        let overview: MonthOverview
        let budgetUsage: BudgetUsage?
        let entries: [Entry]
    }
}

extension EntryModel.Output {
    var currentMonth: MonthSummary {
        monthCache.value {
            makeMonthSummary()
        }
    }
}

private extension EntryModel.Output {
    var saveAction: String {
        switch (isEditing, state.fields.type) {
        case (true, _): "変更を保存"
        case (false, .transfer): "振り替える"
        case (false, _): "記録する"
        }
    }

    var ownAmount: Int {
        guard state.fields.type == .expense else {
            return amount
        }

        return max(amount - (input.original?.refundAmount ?? 0), 0)
    }

    func monthTotals(matching isIncluded: (Entry) -> Bool) -> (current: Int, after: Int) {
        let period = monthOverview.period
        let entries = currentMonth.entries.filter(isIncluded)
        let current = entries.reduce(0) { $0 + $1.ownAmount }
        let originalId = input.original?.id
        let previous = entries.first { $0.id == originalId }?.ownAmount ?? 0
        let added = period.contains(state.payment.date) ? ownAmount : 0
        return (current, current - previous + added)
    }

    func makeMonthSummary() -> MonthSummary {
        let overview = MonthOverview(
            list: input.history,
            budgets: input.budgets,
            recurrings: [],
            monthStartDay: input.monthStartDay,
            carryoverFrom: input.carryoverFrom,
            today: input.today
        )

        return MonthSummary(
            overview: overview,
            budgetUsage: overview.budgetUsage,
            entries: overview.monthDays.flatMap(\.entries)
        )
    }
}
