import Core

public extension HomeModel.Output {
    var weekDays: [HomeWeekDay] {
        let week = input.today.week(startingOn: input.weekStart)
        let days = input.list.value?.days ?? []

        return (0..<7).map { offset in
            let date = week.lowerBound.adding(days: offset)
            let amount = days.first { $0.date == date }?.expenseTotal ?? 0

            return HomeWeekDay(
                date: date,
                amount: amount,
                isToday: date == input.today,
                isAhead: date > input.today
            )
        }
    }

    var weekTotal: Int {
        weekDays.reduce(0) { $0 + $1.amount }
    }
}
