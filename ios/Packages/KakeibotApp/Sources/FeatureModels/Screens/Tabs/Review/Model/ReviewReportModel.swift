import Core
import Observation
import Store

@MainActor
@Observable
public final class ReviewReportModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: ScreenParts

    init(
        review: ReviewModel.Output,
        parts: ScreenParts
    ) {
        let input = Input(checkTime: parts.clock.now)

        self.state = State(wait: parts.wait)
        self.input = input
        self.output = Output(input: input, review: review)
        self.dependencies = parts
    }
}

public extension ReviewReportModel {
    func loadGoals() async {
        let key = output.review.period.commentKey
        let nextKey = output.review.period.adding(1).commentKey

        do {
            let loaded = try await dependencies.database.reviewGoals(for: key)
            let next = try await dependencies.database.reviewGoals(for: nextKey)

            guard key == output.review.period.commentKey else {
                return
            }

            input.goals = loaded + next
        } catch {
            return
        }
    }

    func markSeen() async {
        let period = output.review.period
        let key = period.commentKey

        guard output.newReportKey == key else {
            return
        }

        input.seenReports?.insert(key)

        do {
            let seen = try await dependencies.database.setting(.reviewSeenReports)
            let prefix = "\(period.scale.rawValue):"
            let kept = seen.filter { !$0.hasPrefix(prefix) }

            try await dependencies.database.setSetting(.reviewSeenReports, to: kept.union([key]))
        } catch {
            return
        }
    }
}
