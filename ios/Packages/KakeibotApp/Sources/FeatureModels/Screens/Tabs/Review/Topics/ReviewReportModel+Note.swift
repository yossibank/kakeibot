import Core
import Foundation
import Store

public extension ReviewReportModel {
    struct NoteTrigger: Hashable {
        let period: String
        let basis: String?
    }
}

public extension ReviewReportModel {
    func refreshNotes() async {
        let now = dependencies.clock.now
        let review = output.review
        let key = Self.summaryKey(review.period.commentKey)
        let facts = output.closingFacts
        let basis = facts.basis
        let request = "\(key)\n\(basis)"

        guard
            review.input.list.isLoaded,
            !review.isCurrentPeriod,
            review.entryCount(in: review.period.range) >= ReviewComment.minimumEntries,
            state.noteRequests.begin(request)
        else {
            return
        }

        let saved = try? await dependencies.database.reviewComment(for: key)

        if let saved,
           !saved.needsRewrite(basis: basis) {
            input.notes[key] = saved.body
            return
        }

        let names = output.closingContent.rows.map(\.name)

        guard let body = await Self.writeSummary(
            facts: facts,
            scale: review.input.scale,
            categories: names
        )
        else {
            state.noteRequests.cancel(request)
            return
        }

        let comment = ReviewComment(
            period: key,
            body: body,
            basis: basis,
            createdAt: now
        )

        try? await dependencies.database.saveReviewComment(comment)
        input.notes[key] = body
    }
}

private extension ReviewReportModel {
    static let dailyRatio = 0.8

    static func summaryKey(_ key: String) -> String {
        "summary:\(key)"
    }

    static func verdict(of pace: ReviewPace?) -> ReviewClosingFacts.Verdict? {
        guard let pace else {
            return nil
        }

        switch pace.basis {
        case .budget:
            return pace.verdict == .over ? .overBudget : .withinBudget

        case .average:
            return switch ReviewCompare.tone(amount: pace.spent, average: pace.limit) {
            case .more: .more
            case .less: .less
            case .usual: .usual
            }
        }
    }

    static func writeSummary(
        facts: ReviewClosingFacts,
        scale: ReviewPeriod.Scale,
        categories: [String]
    ) async -> String? {
        guard #available(iOS 26.0, *) else {
            return nil
        }

        return await ReviewNoteWriter.summary(facts: facts, scale: scale, categories: categories)
    }
}

public extension ReviewReportModel.Output {
    var closingNotes: ReviewClosing.Notes {
        let period = review.period
        let history = (1...ReviewModel.averagePeriods).map { period.adding(-$0).range }
        let rising = closingContent.rows.filter { $0.row.tone == .more }

        let pairs = rising.compactMap { item in
            let why = ReviewCompare.why(
                entries: review.entries,
                categoryId: item.id,
                in: period.range,
                history: history
            )

            return why.map { (item.id, $0) }
        }

        return ReviewClosing.Notes(
            summary: input.notes[ReviewReportModel.summaryKey(period.commentKey)],
            whys: Dictionary(uniqueKeysWithValues: pairs)
        )
    }

    var noteTrigger: ReviewReportModel.NoteTrigger {
        let basis = !review.input.list.isLoaded ? nil : closingFacts.basis
        return ReviewReportModel.NoteTrigger(period: review.period.commentKey, basis: basis)
    }
}

private extension ReviewReportModel.Output {
    var closingFacts: ReviewClosingFacts {
        let content = closingContent
        let range = content.range
        let totalDays = range.lowerBound.days(until: range.upperBound) + 1
        let recorded = Double(content.streak.days.count) / Double(totalDays)

        return ReviewClosingFacts(
            verdict: ReviewReportModel.verdict(of: content.pace),
            more: content.rows.filter { $0.row.tone == .more }.map(\.name),
            less: content.rows.filter { $0.row.tone == .less }.map(\.name),
            isGoalAchieved: closingGoals.answer?.goal.isAchieved,
            recordsDaily: recorded >= ReviewReportModel.dailyRatio
        )
    }
}
