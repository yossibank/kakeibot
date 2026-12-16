import Core

public struct HomeWeekDay: Identifiable, Equatable, Sendable {
    public let date: LocalDate
    public let amount: Int
    public let isToday: Bool
    public let isAhead: Bool
}

public extension HomeWeekDay {
    var id: LocalDate {
        date
    }

    var label: String {
        date.weekday.shortName
    }
}
