import Core
import Foundation
import Store

public extension RecordsModel {
    struct ListDay: Identifiable, Hashable {
        public let date: LocalDate
        public let day: EntryDay?
    }
}

public extension RecordsModel.ListDay {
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
