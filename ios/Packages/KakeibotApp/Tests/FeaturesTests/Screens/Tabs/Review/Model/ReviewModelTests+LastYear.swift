import Core
import FeatureModels
import Store
import Testing
import TestSupport

extension ReviewModelTests {
    @Test
    func comparesWithSameMonthOfLastYear() async throws {
        let setup = try await RecordsModelTests.Setup()

        try await setup.save(.expense, amount: 5000, on: "2026-10-03")
        try await setup.saveDaily(amount: 800, on: "2026-10-05")
        try await setup.save(.expense, amount: 3000, on: "2025-10-17")
        try await setup.save(.expense, amount: 9000, on: "2025-10-18")
        try await setup.save(.expense, amount: 700, on: "2024-10-02")

        let model = ReviewModel(parts: .system(setup.database), today: setup.today)

        try await observe(model) {
            model.input.list.isLoaded
        }

        let lastYear = try #require(model.output.lastYear)

        #expect(lastYear.name == "去年の10月")
        #expect(lastYear.note == "去年の 10/17 まで")
        #expect(lastYear.total == 5800)
        #expect(lastYear.previousTotal == 3000)
        #expect(lastYear.rows.map(\.change) == [2000, 800])
        #expect(lastYear.rows.first?.share?.amount == 5000)

        model.move(by: -12)
        let older = try #require(model.output.lastYear)

        #expect(older.name == "前の年の10月")
        #expect(older.note == "前の年の10月")
        #expect(older.total == 12000)
        #expect(older.previousTotal == 700)
    }

    @Test
    func hidesLastYearOutsideMonthlyExpense() async throws {
        let setup = try await RecordsModelTests.Setup()

        try await setup.save(.expense, amount: 5000, on: "2026-10-03")
        try await setup.save(.expense, amount: 3000, on: "2025-10-05")

        let model = ReviewModel(parts: .system(setup.database), today: setup.today)

        try await observe(model) {
            model.input.list.isLoaded
        }

        #expect(model.output.lastYear != nil)

        model.setKind(.balance)
        #expect(model.output.lastYear == nil)

        model.setKind(.expense)
        model.setScale(.week)
        #expect(model.output.lastYear == nil)

        model.setScale(.month)
        model.move(by: -1)
        #expect(model.output.lastYear == nil)
    }
}
