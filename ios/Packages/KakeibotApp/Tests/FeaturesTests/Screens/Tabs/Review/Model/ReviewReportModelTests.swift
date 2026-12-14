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

    @Test
    func showsYearCardFromLastMonthOfYear() async throws {
        let model = try await Self.model(closedEntries: 8, budget: 10000)
        let report = model.newReportModel()

        model.setScale(.year)

        #expect(report.output.yearSummary == nil)

        try model.setToday(#require(LocalDate("2026-12-12")))
        let partial = try #require(report.output.yearSummary)

        #expect(partial.title == "2026年のまとめ")
        #expect(partial.note == "12/12まで")
        #expect(partial.recordedDays == 11)
        #expect(partial.longest == 8)
        #expect(partial.entryCount == 11)
        #expect(partial.withinBudget == 10)
        #expect(partial.months.count == 12)
        #expect(partial.columns == 31)
        #expect(partial.months[8].title == "9月")
        #expect(partial.marks.map(\.title) == ["1", "10", "20", "30"])
        #expect(partial.marks.map(\.column) == [0, 9, 19, 29])
        #expect(partial.hasUpcoming)
        #expect(partial.months[8].days[7] == .recorded(run: 8))
        #expect(partial.isLongest(partial.months[8].days[7]))
        #expect(!partial.isLongest(partial.months[8].days[8]))
        #expect(partial.months[8].days[8] == .empty)
        #expect(partial.months[11].days[11] == .empty)
        #expect(partial.months[11].days[12] == .upcoming)

        try model.setToday(#require(LocalDate("2027-01-05")))

        #expect(report.output.yearSummary == nil)

        model.move(by: -1)
        let closed = try #require(report.output.yearSummary)

        #expect(closed.note == nil)
        #expect(!closed.hasUpcoming)
        #expect(closed.withinBudget == 11)
    }

    @Test
    func hidesBudgetOfYearCardWithoutBudget() async throws {
        let model = try await Self.model(closedEntries: 2)
        let report = model.newReportModel()

        model.setScale(.year)
        try model.setToday(#require(LocalDate("2026-12-12")))
        let card = try #require(report.output.yearSummary)

        #expect(card.withinBudget == nil)
    }

    @Test
    func widensYearCardForShiftedMonths() async throws {
        let startDay = try #require(MonthStartDay(25, shift: .previous))
        let model = try await Self.model(closedEntries: 2, monthStartDay: startDay)
        let report = model.newReportModel()

        model.setScale(.year)
        try model.setToday(#require(LocalDate("2026-12-12")))
        let card = try #require(report.output.yearSummary)

        #expect(card.months.count == 12)
        #expect(card.columns == 33)
        #expect(card.marks.map(\.title) == ["1日目", "10日目", "20日目", "30日目"])
    }

    @Test
    func sharesYearCardOnceAtATime() async throws {
        let report = try await Self.model(closedEntries: 2).newReportModel()
        var shared = 0

        await report.shareYear {
            shared += 1
            #expect(report.state.task.isRunning)

            await report.shareYear {
                shared += 1
            }
        }

        #expect(shared == 1)
        #expect(!report.state.task.isRunning)
        #expect(report.state.notices.error.message == nil)
    }

    @Test
    func tellsWhenSharingYearFails() async throws {
        let report = try await Self.model(closedEntries: 2).newReportModel()

        await report.shareYear {
            throw CocoaError(.fileWriteUnknown)
        }

        #expect(report.state.notices.error.message == ReviewReportModel.shareFailedMessage)
        #expect(!report.state.task.isRunning)
    }
}

private extension ReviewReportModelTests {
    static func model(
        closedEntries: Int,
        budget: Int? = nil,
        monthStartDay: MonthStartDay = .first
    ) async throws -> ReviewModel {
        let setup = try await RecordsModelTests.Setup()
        let start = try #require(LocalDate("2026-01-01")).yearMonth

        try await setup.database.setSetting(.monthStartDay, to: monthStartDay)

        if let budget {
            try await setup.database.setBudget(budget, for: nil, from: start)
        }

        for month in ["06", "07", "08"] {
            try await setup.save(.expense, amount: 1500, on: "2026-\(month)-10", memo: "カフェ")
        }

        for day in 1...closedEntries {
            try await setup.save(.expense, amount: 1500, on: "2026-09-0\(day)", memo: "カフェ")
        }

        let model = ReviewModel(parts: .system(setup.database), today: setup.today)

        try await ReviewModelTests().observe(model) {
            model.input.list.isLoaded
                && model.input.budgets.isEmpty == (budget == nil)
                && model.input.monthStartDay == monthStartDay
        }

        return model
    }
}
