public struct ReviewBalanceTrend: Hashable, Sendable {
    public let points: [Point]

    public init(
        entries: [Entry],
        period: ReviewPeriod,
        count: Int = 6
    ) {
        let all = (0..<count).reversed().map { offset in
            let target = period.adding(-offset)
            let summary = ReviewSummary(entries: entries, in: target.range)

            return Point(
                period: target,
                income: summary.income.total,
                expense: summary.expense.total
            )
        }

        let recorded = Array(all.drop { $0.income == 0 && $0.expense == 0 })

        self.points = recorded.count > 1 ? recorded : []
    }
}

public extension ReviewBalanceTrend {
    struct Point: Hashable, Identifiable, Sendable {
        public let period: ReviewPeriod
        public let income: Int
        public let expense: Int
    }
}

public extension ReviewBalanceTrend {
    var surplusCount: Int {
        points.count { $0.balance >= 0 }
    }

    var average: Int {
        guard !points.isEmpty else {
            return 0
        }

        return points.map(\.balance).reduce(0, +) / points.count
    }

    var peak: Int {
        points.flatMap { [$0.income, $0.expense] }.max() ?? 0
    }
}

public extension ReviewBalanceTrend.Point {
    var id: LocalDate {
        period.range.lowerBound
    }

    var balance: Int {
        income - expense
    }
}
