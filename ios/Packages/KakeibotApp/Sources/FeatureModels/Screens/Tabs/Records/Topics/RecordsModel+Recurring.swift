import Core
import Foundation
import Store

public extension RecordsModel {
    struct ListDay: Identifiable, Hashable {
        public let date: LocalDate
        public let day: EntryDay?
    }

    struct UpcomingPlan: Equatable {
        public let days: [Day]
        public let expense: Int
        public let income: Int
        public let transferCount: Int
    }
}

public extension RecordsModel {
    func toggleUpcoming() {
        state.presented.isUpcomingOpen.toggle()
    }
}

public extension RecordsModel.UpcomingPlan {
    struct Day: Identifiable, Equatable {
        public let date: LocalDate
        public let recurrings: [Recurring]
    }
}

public extension RecordsModel.ListDay {
    var id: LocalDate {
        date
    }
}

public extension RecordsModel.UpcomingPlan {
    var count: Int {
        days.reduce(0) { $0 + $1.recurrings.count }
    }
}

public extension RecordsModel.UpcomingPlan.Day {
    var id: LocalDate {
        date
    }
}

public extension RecordsModel.Output {
    var listDays: [RecordsModel.ListDay] {
        let recorded = days.map { day in
            RecordsModel.ListDay(date: day.date, day: day)
        }

        let recordedDates = Set(days.map(\.date))

        let planned = upcomingDates
            .filter { !recordedDates.contains($0) }
            .map { date in
                RecordsModel.ListDay(date: date, day: nil)
            }

        let all = recorded + planned
        let future = all.filter { $0.date > input.today }.sorted { $0.date < $1.date }
        let past = all.filter { $0.date <= input.today }.sorted { $0.date > $1.date }

        return future + past
    }

    var upcomingDates: [LocalDate] {
        let start = max(period.lowerBound, input.today.adding(days: 1))

        guard
            filterTitle == nil,
            start <= period.upperBound
        else {
            return []
        }

        let dates = input.recurrings.flatMap { recurring in
            recurring.dates(from: start, through: period.upperBound)
        }

        return Set(dates).sorted()
    }

    var upcomingPlan: RecordsModel.UpcomingPlan? {
        let days = listDays
            .filter { $0.day == nil }
            .map { RecordsModel.UpcomingPlan.Day(
                date: $0.date,
                recurrings: listRecurrings(on: $0.date)
            ) }
            .filter { !$0.recurrings.isEmpty }

        guard !days.isEmpty else {
            return nil
        }

        var expense = 0
        var income = 0
        var transferCount = 0

        for day in days {
            for recurring in day.recurrings {
                switch recurring.type {
                case .expense: expense += amount(of: recurring, on: day.date)
                case .income: income += amount(of: recurring, on: day.date)
                case .transfer: transferCount += 1
                }
            }
        }

        return RecordsModel.UpcomingPlan(
            days: days,
            expense: expense,
            income: income,
            transferCount: transferCount
        )
    }

    func listCaptions(in days: [RecordsModel.ListDay]) -> [LocalDate: String] {
        guard let firstFuture = days.first(where: { $0.date > input.today }) else {
            return [:]
        }

        var captions = [firstFuture.date: Self.futureCaption]

        if let firstPast = days.first(where: { $0.date <= input.today }) {
            captions[firstPast.date] = Self.pastCaption
        }

        return captions
    }

    func listRecurrings(on date: LocalDate) -> [Recurring] {
        guard
            filterTitle == nil,
            !state.fields.isSearching
        else {
            return []
        }

        return upcomingRecurrings(on: date)
    }

    func upcomingRecurrings(on date: LocalDate) -> [Recurring] {
        guard date > input.today else {
            return []
        }

        return input.recurrings.filter { recurring in
            !recurring.dates(from: date, through: date).isEmpty
        }
    }

    func amount(
        of recurring: Recurring,
        on date: LocalDate
    ) -> Int {
        input.list.value?.amount(of: recurring, on: date) ?? recurring.scheduledAmount(paidOn: date)
    }

    func title(of recurring: Recurring) -> String {
        input.list.value?.title(of: recurring) ?? Self.recurringTitle
    }
}

private extension RecordsModel.Output {
    static let recurringTitle = "固定費"
    static let futureCaption = "これから"
    static let pastCaption = "これまで"
}
