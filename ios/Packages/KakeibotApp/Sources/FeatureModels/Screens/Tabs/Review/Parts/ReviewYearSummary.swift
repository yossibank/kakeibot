import Core

public struct ReviewYearSummary: Hashable, Sendable {
    public let title: String
    public let note: String?
    public let months: [Month]
    public let recordedDays: Int
    public let longest: Int
    public let entryCount: Int
    public let noSpendDays: Int
    public let withinBudget: Int?
}

public extension ReviewYearSummary {
    struct Month: Hashable, Sendable {
        public let days: [Day]
    }

    enum Day: Hashable, Sendable {
        case recorded
        case empty
        case upcoming
    }
}

public extension ReviewYearSummary {
    var columns: Int {
        max(Self.usualColumns, months.map(\.days.count).max() ?? 0)
    }
}

private extension ReviewYearSummary {
    static let usualColumns = 31
}

extension ReviewYearSummary.Month {
    init(
        range: ClosedRange<LocalDate>,
        recorded: Set<LocalDate>,
        today: LocalDate
    ) {
        let count = range.lowerBound.days(until: range.upperBound) + 1

        self.days = (0..<count).map { offset in
            let date = range.lowerBound.adding(days: offset)

            guard date <= today else {
                return .upcoming
            }

            return recorded.contains(date) ? .recorded : .empty
        }
    }
}
