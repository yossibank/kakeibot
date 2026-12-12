import Core
import Foundation
import Store

public extension HomeModel {
    @MainActor
    final class Output {
        let input: Input
        let state: State

        private let figuresCache = Derived<HomeFigures>()
        private let templatesCache = Derived<[EntryTemplate]>()

        init(
            input: Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension HomeModel.Output {
    var overview: MonthOverview {
        figures.overview
    }

    var billPages: [BillPage] {
        figures.billPages
    }

    var billPage: Int {
        BillPage.clamped(state.fields.billPage, in: billPages)
    }

    var templates: [EntryTemplate] {
        templatesCache.value {
            let shown = input.allTemplates.filter { $0.type == state.fields.templateType }
            let list = input.list.value
            return list?.ordered(shown, by: input.templateOrder, today: input.today) ?? shown
        }
    }

    var monthStartDay: MonthStartDay {
        input.monthStartDay
    }

    var showsNoRecords: Bool {
        input.list.isLoaded && recentRows.isEmpty
    }

    var recentDays: [HomeRecentDay] {
        guard let list = input.list.value else {
            return []
        }

        var days: [HomeRecentDay] = []
        var count = 0

        for day in list.days where count < HomeModel.recentLimit {
            let rows = day.entries
                .prefix(HomeModel.recentLimit - count)
                .map { EntryRowItem($0, in: list) }

            guard !rows.isEmpty else {
                continue
            }

            count += rows.count
            days.append(HomeRecentDay(date: day.date, title: dayTitle(for: day.date), rows: rows))
        }

        return days
    }

    var recentRows: [EntryRowItem] {
        recentDays.flatMap(\.rows)
    }

    var homeLayout: HomeLayout {
        HomeLayout(order: input.homeSections, hidden: input.homeHiddenSections)
    }

    var month: YearMonth {
        overview.month
    }

    var period: ClosedRange<LocalDate> {
        overview.period
    }

    var monthRangeText: String {
        PeriodText.range(period)
    }

    var headerText: String {
        let daysLeft = input.today.days(until: period.upperBound) + 1
        return "\(monthRangeText)・あと \(daysLeft) 日"
    }

    var monthExpense: Int {
        overview.monthExpense
    }

    var periodRecurrings: [PeriodRecurring] {
        overview.periodRecurrings
    }

    var recurringExpense: Int {
        overview.recurringExpense
    }

    var recurringIncome: Int {
        overview.recurringIncome
    }

    var paidRecurringExpense: Int {
        overview.paidRecurringExpense
    }

    var upcomingRecurringExpense: Int {
        overview.upcomingRecurringExpense
    }

    var paidRecurringRatio: Double {
        overview.paidRecurringRatio
    }

    var monthIncome: Int {
        overview.monthIncome
    }

    var todayExpense: Int {
        overview.todayExpense
    }

    var yesterdayExpense: Int {
        overview.yesterdayExpense
    }

    var middleTitle: String {
        budgetUsage == nil ? "昨日の支出" : "今月の支出"
    }

    var middleAmount: Int {
        budgetUsage == nil ? yesterdayExpense : monthExpense
    }

    var budgetUsage: BudgetUsage? {
        overview.budgetUsage
    }

    var stampTallies: [StampBook.Tally] {
        input.stampBook?.tallies(in: period) ?? []
    }

    func title(of recurring: Recurring) -> String {
        input.list.value?.title(of: recurring) ?? Recurring.defaultTitle
    }

    func place(of recurring: Recurring) -> String? {
        input.list.value?.place(of: recurring)
    }

    func walletName(of recurring: Recurring) -> String? {
        input.list.value?.wallets[recurring.walletId]?.name
    }

    func icon(of recurring: Recurring) -> Icon? {
        input.list.value?.icon(of: recurring)
    }

    func icon(for template: EntryTemplate) -> Icon? {
        input.list.value?.icon(for: template)
    }

    func stampDays(of tally: StampBook.Tally) -> [LocalDate] {
        input.stampBook?.days(of: tally, in: period) ?? []
    }

    func day(on date: LocalDate) -> EntryDay? {
        input.list.value?.days.first { $0.date == date }
    }

    func templateSections(matching query: String) -> [HomeModel.TemplateSection] {
        let trimmed = query.trimmingCharacters(in: .whitespaces)

        let matched = templates.filter { template in
            trimmed.isEmpty
                || template.name.localizedStandardContains(trimmed)
                || detail(for: template).localizedStandardContains(trimmed)
        }

        let categories = (input.list.value.map { Array($0.categories.values) } ?? [])
            .sorted { $0.sortOrder < $1.sortOrder }

        return categories.compactMap { category in
            let templates = matched.filter { $0.categoryId == category.id }

            guard !templates.isEmpty else {
                return nil
            }

            return HomeModel.TemplateSection(
                id: category.id,
                title: category.name,
                templates: templates
            )
        }
    }

    func detail(for template: EntryTemplate) -> String {
        input.list.value?.detail(for: template) ?? ""
    }
}

private extension HomeModel.Output {
    var figures: HomeFigures {
        figuresCache.value {
            let bills = input.list.value?.upcomingCardBills(
                recurrings: input.recurrings,
                after: input.today,
                count: BillPage.limit
            )

            let overview = MonthOverview(
                list: input.list.value,
                budgets: input.budgets,
                recurrings: input.recurrings,
                monthStartDay: input.monthStartDay,
                carryoverFrom: input.carryoverFrom,
                today: input.today
            )

            return HomeFigures(overview: overview, billPages: BillPage.pages(of: bills ?? []))
        }
    }

    func dayTitle(for date: LocalDate) -> String {
        switch date {
        case input.today: "今日 \(date.monthDayText)"
        case input.today.adding(days: -1): "昨日 \(date.monthDayText)"
        default: date.monthDayText
        }
    }
}

private struct HomeFigures {
    let overview: MonthOverview
    let billPages: [BillPage]
}
