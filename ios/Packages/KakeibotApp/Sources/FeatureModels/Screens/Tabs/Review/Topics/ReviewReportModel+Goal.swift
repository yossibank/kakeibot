import Core
import Foundation
import Store

public extension ReviewReportModel {
    struct GoalTrigger: Hashable {
        let period: ReviewPeriod
        let isLoaded: Bool
    }
}

public extension ReviewReportModel {
    func refreshGoals() async {
        guard output.review.input.list.isLoaded else {
            return
        }

        let now = dependencies.clock.now

        input.checkTime = now

        let current = output.review.currentPeriod
        let closed = current.previous

        do {
            try await checkGoals(of: closed, now: now)
            try await makeGoal(after: closed, for: current, now: now)
            input.seenReports = try await dependencies.database.setting(.reviewSeenReports)
        } catch {
            return
        }

        await loadGoals()
    }
}

private extension ReviewReportModel {
    func checkGoals(
        of closed: ReviewPeriod,
        now: Date
    ) async throws {
        let goals = try await dependencies.database.reviewGoals(for: closed.commentKey)

        for goal in goals where goal.checkedAt == nil {
            let checked = goal.checked(entries: output.review.entries, in: closed.range, now: now)
            try await dependencies.database.saveReviewGoal(checked)
        }
    }

    func makeGoal(
        after closed: ReviewPeriod,
        for current: ReviewPeriod,
        now: Date
    ) async throws {
        let existing = try await dependencies.database.reviewGoals(for: current.commentKey)
        let count = output.review.entryCount(in: closed.range)

        guard
            existing.isEmpty,
            count >= ReviewComment.minimumEntries
        else {
            return
        }

        let history = (1...ReviewModel.averagePeriods).map { closed.adding(-$0).range }

        let goal = ReviewGoal.make(
            entries: output.review.entries,
            closed: closed.range,
            history: history,
            period: current.commentKey,
            now: now
        )

        if let goal {
            try await dependencies.database.saveReviewGoal(goal)
        }
    }
}

public extension ReviewReportModel.Output {
    var goalTrigger: ReviewReportModel.GoalTrigger {
        ReviewReportModel.GoalTrigger(
            period: review.currentPeriod,
            isLoaded: review.input.list.isLoaded
        )
    }

    var goalItems: [ReviewGoalItem] {
        let period = review.period

        return input.goals.filter { $0.period == period.commentKey }.compactMap { goal in
            goalItem(goal, in: period)
        }
    }

    var closingGoals: ReviewClosing.Goals {
        let period = review.period
        let next = period.adding(1)
        let answer = input.goals.first { $0.period == period.commentKey }
        let checked = answer.map { answered($0, now: input.checkTime) }
        let nextGoal = input.goals.first { $0.period == next.commentKey }
        let nextItem = nextGoal.flatMap { goalItem($0, in: next) }
        let count = review.entryCount(in: period.range)
        let hasMore = closingContent.rows.contains { $0.row.tone == .more }

        let rests = next == review.currentPeriod
            && count >= ReviewComment.minimumEntries
            && !hasMore

        let nextCard: ReviewClosing.Next = if let nextItem {
            .goal(nextItem, reason: goalReason(for: nextItem))
        } else if rests {
            .rest
        } else {
            .none
        }

        return ReviewClosing.Goals(
            answer: checked.flatMap { goalItem($0, in: period) },
            next: nextCard,
            nextName: next.displayName,
            nextStart: next.range.lowerBound,
            checkDate: next.range.upperBound.adding(days: 1)
        )
    }

    internal func goalItem(
        _ goal: ReviewGoal,
        in period: ReviewPeriod
    ) -> ReviewGoalItem? {
        let categories = review.input.list.value?.categories

        guard let category = goal.categoryId.flatMap({ categories?[$0]?.name }) else {
            return nil
        }

        let progress = goal.progress(
            of: review.entries,
            in: period.range,
            today: review.input.today
        )

        return ReviewGoalItem(
            goal: goal,
            name: goal.memo ?? category,
            categoryName: category,
            progress: progress
        )
    }
}

private extension ReviewReportModel.Output {
    func answered(
        _ goal: ReviewGoal,
        now: Date
    ) -> ReviewGoal {
        guard goal.checkedAt == nil else {
            return goal
        }

        return goal.checked(entries: review.entries, in: review.period.range, now: now)
    }
}
