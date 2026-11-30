public enum Weekday: String, CaseIterable, Codable, Sendable {
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday

    init(daysSinceMonday days: Int) {
        let index = (days % 7 + 7) % 7

        self = Self.allCases[index]
    }
}

public extension Weekday {
    var shortName: String {
        switch self {
        case .monday: "月"
        case .tuesday: "火"
        case .wednesday: "水"
        case .thursday: "木"
        case .friday: "金"
        case .saturday: "土"
        case .sunday: "日"
        }
    }

    static func week(startingOn weekStart: Weekday) -> [Weekday] {
        (0..<7).map { Weekday(daysSinceMonday: weekStart.daysSinceMonday + $0) }
    }
}

extension Weekday {
    var daysSinceMonday: Int {
        switch self {
        case .monday: 0
        case .tuesday: 1
        case .wednesday: 2
        case .thursday: 3
        case .friday: 4
        case .saturday: 5
        case .sunday: 6
        }
    }
}
