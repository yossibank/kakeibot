@testable import AppWidget
import Core
import Foundation
import Store
import Testing

struct CalendarWidgetSummaryTests {
    @Test
    func sumsExpensesByDayOfMonth() async throws {
        let setup = try await BudgetWidgetSummaryTests.Setup()
        let lastMonth = setup.monday.adding(days: -20)
        try await setup.saveEntry(amount: 300, on: setup.monday)
        try await setup.saveEntry(amount: 200, on: setup.monday)
        try await setup.saveEntry(amount: 900, on: setup.monday.adding(days: -1))
        try await setup.saveEntry(amount: 7000, on: lastMonth)
        let overview = try await setup.database.widgetOverview(on: setup.monday)

        let summary = CalendarWidgetSummary(overview, weekStart: .sunday)

        #expect(summary.title == "10月")
        #expect(summary.todayExpense == 500)
        #expect(summary.monthExpense == 1400)
        #expect(summary.peak == 900)
        #expect(summary.expense(on: lastMonth) == 0)
        #expect(summary.usage == nil)
    }

    @Test
    func startsWeeksOnChosenWeekday() async throws {
        let setup = try await BudgetWidgetSummaryTests.Setup()
        let overview = try await setup.database.widgetOverview(on: setup.monday)

        let fromSunday = CalendarWidgetSummary(overview, weekStart: .sunday)
        let fromMonday = CalendarWidgetSummary(overview, weekStart: .monday)

        #expect(fromSunday.weeks[2].first == setup.monday.adding(days: -1))
        #expect(fromMonday.weeks[2].first == setup.monday)
        #expect(fromMonday.weekdays.first == .monday)
    }

    @Test
    func clearsDaysWhenMonthChanges() async throws {
        let setup = try await BudgetWidgetSummaryTests.Setup()
        try await setup.saveEntry(amount: 300, on: setup.monday)
        let overview = try await setup.database.widgetOverview(on: setup.monday)
        let nextMonth = overview.moved(to: setup.monday.adding(days: 20))

        let summary = CalendarWidgetSummary(nextMonth, weekStart: .sunday)

        #expect(summary.title == "11月")
        #expect(summary.monthExpense == 0)
        #expect(summary.peak == 0)
    }
}
