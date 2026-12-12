import Core

extension ReviewModel {
    static let averagePeriods = 3
}

public extension ReviewModel.Output {
    var elapsedRange: ClosedRange<LocalDate> {
        let range = period.range
        let end = range.contains(input.today) ? input.today : range.upperBound
        return range.lowerBound...end
    }

    var pace: ReviewPace? {
        let spent = ReviewSummary(entries: entries, in: elapsedRange).expense.total

        if let limit = budgetLimit(of: period) {
            return ReviewPace(
                limit: limit,
                basis: .budget,
                spent: spent,
                range: period.range,
                today: input.today
            )
        }

        let totals = (1...ReviewModel.averagePeriods)
            .map { ReviewSummary(entries: entries, in: period.adding(-$0).range).expense.total }
            .filter { $0 > 0 }

        guard !totals.isEmpty else {
            return nil
        }

        return ReviewPace(
            limit: totals.reduce(0, +) / totals.count,
            basis: .average(periods: totals.count),
            spent: spent,
            range: period.range,
            today: input.today
        )
    }
}

extension ReviewModel.Output {
    func budgetLimit(of period: ReviewPeriod) -> Int? {
        guard period.scale == .month else {
            return nil
        }

        let month = period.range.upperBound.yearMonth

        return input.budgets.amount(for: nil, in: month).map { $0 + carryover(into: month) }
    }
}
