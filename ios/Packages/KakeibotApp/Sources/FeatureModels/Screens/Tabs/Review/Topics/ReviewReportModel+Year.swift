import Core

public extension ReviewReportModel {
    static let shareFailedMessage = "共有できませんでした"

    func shareYear(_ share: @MainActor () async throws -> Void) async {
        guard !state.task.isRunning else {
            return
        }

        do {
            try await state.task.attempt(share)
        } catch {
            state.notices.error.show(Self.shareFailedMessage)
        }
    }
}

public extension ReviewReportModel.Output {
    var yearSummary: ReviewYearSummary? {
        guard review.input.scale == .year else {
            return nil
        }

        return yearSummaries.value(for: review.period.range) {
            makeYearSummary()
        }
    }
}

private extension ReviewReportModel.Output {
    func makeYearSummary() -> ReviewYearSummary? {
        let range = review.period.range
        let today = review.input.today
        let months = review.monthsOfYear
        let isClosed = range.upperBound < today

        guard
            let last = months.last,
            isClosed || last.state == .current
        else {
            return nil
        }

        let streak = ReviewStreak(
            entries: review.entries,
            noSpendDays: review.input.noSpendDays,
            in: range.lowerBound...min(range.upperBound, today)
        )

        guard !streak.days.isEmpty else {
            return nil
        }

        let budgeted = months.compactMap(\.isWithinBudget)
        let runs = streak.runs

        return ReviewYearSummary(
            title: "\(review.period.displayName)のまとめ",
            note: isClosed ? nil : "\(today.monthDayText)まで",
            months: months.map { month in
                ReviewYearSummary.Month(
                    title: month.name,
                    range: month.range,
                    runs: runs,
                    today: today
                )
            },
            recordedDays: streak.days.count,
            longest: streak.longest,
            entryCount: streak.count,
            noSpendDays: streak.noSpendDays.count,
            withinBudget: budgeted.isEmpty ? nil : budgeted.count { $0 },
            startsOnFirst: review.input.monthStartDay == .first
        )
    }
}
