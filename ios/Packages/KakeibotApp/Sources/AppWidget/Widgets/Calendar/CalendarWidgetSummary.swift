import Core

struct CalendarWidgetSummary: Hashable, Sendable {
    let month: Int
    let today: LocalDate
    let monthExpense: Int
    let usage: BudgetUsage?
    let weekdays: [Weekday]
    let weeks: [[LocalDate?]]
    let expenses: [LocalDate: Int]
}

extension CalendarWidgetSummary {
    var title: String {
        "\(month)月"
    }

    var todayExpense: Int {
        expense(on: today)
    }

    var peak: Int {
        expenses.values.max() ?? 0
    }

    init(
        _ overview: MonthOverview,
        weekStart: Weekday
    ) {
        let expenses = overview.monthDays.map { ($0.date, $0.expenseTotal) }

        self.init(
            month: overview.month.month,
            today: overview.today,
            monthExpense: overview.monthExpense,
            usage: overview.budgetUsage,
            weekdays: Weekday.week(startingOn: weekStart),
            weeks: overview.period.weeks(startingOn: weekStart),
            expenses: Dictionary(uniqueKeysWithValues: expenses)
        )
    }

    static func sample(on today: LocalDate) -> CalendarWidgetSummary {
        let amounts = [2340, 1720, 4600, 0, 5500, 1640, 7120, 2940, 1340, 0, 5180, 3200]
        let period = today.yearMonth.period(startingOn: .first)

        let expenses = (0..<today.day).map { index in
            (period.lowerBound.adding(days: index), amounts[index % amounts.count])
        }

        let total = expenses.reduce(0) { $0 + $1.1 }

        let usage = BudgetUsage(
            budget: 150_000,
            spent: total,
            today: today,
            periodEnd: period.upperBound
        )

        return CalendarWidgetSummary(
            month: today.yearMonth.month,
            today: today,
            monthExpense: total,
            usage: usage,
            weekdays: Weekday.week(startingOn: .sunday),
            weeks: period.weeks(startingOn: .sunday),
            expenses: Dictionary(uniqueKeysWithValues: expenses)
        )
    }

    func expense(on date: LocalDate) -> Int {
        expenses[date] ?? 0
    }
}
