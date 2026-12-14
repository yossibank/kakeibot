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

    let startsOnFirst: Bool
}

public extension ReviewYearSummary {
    struct Month: Hashable, Sendable {
        public let title: String
        public let days: [Day]
    }

    enum Day: Hashable, Sendable {
        case recorded(run: Int)
        case empty
        case upcoming
    }

    struct Mark: Hashable, Sendable {
        public let column: Int
        public let title: String
    }
}

public extension ReviewYearSummary {
    var columns: Int {
        max(Self.usualColumns, months.map(\.days.count).max() ?? 0)
    }

    var marks: [Mark] {
        Self.markedDays.map { day in
            Mark(column: day - 1, title: startsOnFirst ? "\(day)" : "\(day)日目")
        }
    }

    var hasUpcoming: Bool {
        months.contains { $0.days.contains(.upcoming) }
    }

    func isLongest(_ day: Day) -> Bool {
        day == .recorded(run: longest)
    }
}

private extension ReviewYearSummary {
    static let usualColumns = 31
    static let markedDays = [1, 10, 20, 30]
}

extension ReviewYearSummary.Month {
    init(
        title: String,
        range: ClosedRange<LocalDate>,
        runs: [LocalDate: Int],
        today: LocalDate
    ) {
        self.title = title

        let count = range.lowerBound.days(until: range.upperBound) + 1

        self.days = (0..<count).map { offset in
            let date = range.lowerBound.adding(days: offset)

            guard date <= today else {
                return .upcoming
            }

            return runs[date].map { .recorded(run: $0) } ?? .empty
        }
    }
}
