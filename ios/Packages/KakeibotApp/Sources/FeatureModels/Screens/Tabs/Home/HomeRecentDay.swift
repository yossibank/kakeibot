import Core

public struct HomeRecentDay: Identifiable, Equatable, Sendable {
    public let date: LocalDate
    public let title: String
    public let rows: [EntryRowItem]
}

public extension HomeRecentDay {
    var id: LocalDate {
        date
    }
}
