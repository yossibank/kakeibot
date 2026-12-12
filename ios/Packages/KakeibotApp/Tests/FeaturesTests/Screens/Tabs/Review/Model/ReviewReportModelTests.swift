import Core
import FeatureModels
import Foundation
import Store
import Testing
import TestSupport

@MainActor
struct ReviewReportModelTests {
    @Test
    func makesGoalFromClosedPeriod() async throws {
        let model = try await Self.model(closedEntries: 8)
        let report = model.newReportModel()

        await report.refreshGoals()

        let current = report.output.goalItems

        model.move(by: -1)
        await report.loadGoals()

        let next = report.output.closingGoals.next

        #expect(current.map(\.name) == ["カフェ"])
        #expect(report.output.closingContent.spent == 8 * 1500)
        #expect(report.output.closingContent.rows.first?.row.tone == .more)

        guard case let .goal(item, reason) = next else {
            Issue.record("次の一手が無い")
            return
        }

        #expect(item.goal.id == current.first?.goal.id)
        #expect(reason?.isWritten == false)
    }

    @Test
    func hidesNewReportAfterItIsSeen() async throws {
        let model = try await Self.model(closedEntries: 8)
        let report = model.newReportModel()

        await report.refreshGoals()

        let isNew = report.output.hasNewReport

        model.move(by: -1)
        await report.markSeen()
        model.moveToCurrent()
        let isNewAfterSeen = report.output.hasNewReport

        let reopened = model.newReportModel()
        await reopened.refreshGoals()

        #expect(isNew)
        #expect(!isNewAfterSeen)
        #expect(!reopened.output.hasNewReport)
    }

    @Test
    func makesNoGoalFromFewEntries() async throws {
        let model = try await Self.model(closedEntries: 2)
        let report = model.newReportModel()

        await report.refreshGoals()

        #expect(report.output.goalItems.isEmpty)
        #expect(report.output.hasNewReport)
    }
}

private extension ReviewReportModelTests {
    static func model(closedEntries: Int) async throws -> ReviewModel {
        let setup = try await RecordsModelTests.Setup()

        for month in ["06", "07", "08"] {
            try await setup.save(.expense, amount: 1500, on: "2026-\(month)-10", memo: "カフェ")
        }

        for day in 1...closedEntries {
            try await setup.save(.expense, amount: 1500, on: "2026-09-0\(day)", memo: "カフェ")
        }

        let model = ReviewModel(parts: .system(setup.database), today: setup.today)

        try await ReviewModelTests().observe(model) {
            model.input.list.isLoaded
        }

        return model
    }
}
