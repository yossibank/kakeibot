import Core

private extension ReviewModel {
    static let monthsOfLastYear = 12
    static let lastYearRows = 3
}

public extension ReviewModel.Output {
    var lastYear: ReviewLastYear? {
        guard
            input.scale == .month,
            input.kind == .expense
        else {
            return nil
        }

        let range = period.comparisonRange(
            today: input.today,
            back: ReviewModel.monthsOfLastYear
        )

        let previous = summary(in: range).expense

        guard previous.total > 0 else {
            return nil
        }

        let current = summary.expense
        let shownYear = period.range.upperBound.yearMonth.year
        let currentYear = currentPeriod.range.upperBound.yearMonth.year
        let year = shownYear == currentYear ? "去年" : "前の年"
        let name = "\(year)の\(period.displayName)"
        let partialName = "\(year)の \(range.upperBound.monthDayText) まで"

        return ReviewLastYear(
            name: name,
            note: isComparingPartially ? partialName : name,
            total: current.total,
            previousTotal: previous.total,
            rows: lastYearRows(current: current, previous: previous)
        )
    }
}

private extension ReviewModel.Output {
    func lastYearRows(
        current: ReviewSummary.Breakdown,
        previous: ReviewSummary.Breakdown
    ) -> [ReviewLastYear.Row] {
        let ids = Set(current.byCategory.keys).union(previous.byCategory.keys)
        let categories = ids.compactMap { input.list.value?.categories[$0] }

        let change = { (category: EntryCategory) in
            (current.byCategory[category.id] ?? 0) - (previous.byCategory[category.id] ?? 0)
        }

        return categories
            .filter { change($0) != 0 }
            .sorted { lhs, rhs in
                let left = abs(change(lhs))
                let right = abs(change(rhs))
                return left == right ? lhs.name < rhs.name : left > right
            }
            .prefix(ReviewModel.lastYearRows)
            .map { category in
                let amount = current.byCategory[category.id] ?? 0

                return ReviewLastYear.Row(
                    id: category.id,
                    name: category.name,
                    amount: amount,
                    previousAmount: previous.byCategory[category.id] ?? 0,
                    share: amount > 0
                        ? factorShare(categoryId: category.id, memo: nil, name: category.name)
                        : nil
                )
            }
    }
}
