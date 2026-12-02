import Core
import FeatureModels
import Features
import Foundation
import Store
import Testing

@MainActor
struct AssetsAdjustmentModelTests {
    @Test
    func asksToAdjustOnlyNegativeOnHandWallets() async throws {
        let setup = try await AssetsModelTests.Setup()
        try await setup.save(.expense, 37580, on: "2026-10-10", from: setup.cash)
        try await setup.save(.income, 1000, on: "2026-10-10", from: setup.bank)
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)

        await model.load()
        let flags = model.output.rows.map(\.needsAdjustment)

        #expect(flags == [true, false])
    }

    @Test
    func adjustsBalanceToEnteredAmountWithoutSpending() async throws {
        let setup = try await AssetsModelTests.Setup()
        try await setup.save(.expense, 37580, on: "2026-10-10", from: setup.cash)
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let row = try #require(model.output.rows.first)
        let adjust = model.adjustModel(for: row)

        for key in [AmountCalculator.Key.digit(1), .digit(2), .digit(0)] {
            adjust.press(key)
        }

        await adjust.flow.save().value
        await model.load()
        let list = try await setup.database.entryList()

        #expect(adjust.output.difference == 37700)
        #expect(adjust.flow.state.outcome.value?.closes == true)
        #expect(model.output.rows.first?.balance == 120)
        #expect(model.output.rows.first?.needsAdjustment == false)
        #expect(list.adjustments.map(\.date) == [setup.today])
        #expect(list.days.map(\.expenseTotal) == [37580])
    }

    @Test
    func adjustsNegativeBalanceToTypedZero() async throws {
        let setup = try await AssetsModelTests.Setup()
        try await setup.save(.expense, 37580, on: "2026-10-10", from: setup.cash)
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let row = try #require(model.output.rows.first)
        let adjust = model.adjustModel(for: row)

        adjust.press(.digit(0))
        let typed = (adjust.output.isTyped, adjust.flow.output.canSave)
        await adjust.flow.save().value
        await model.load()

        #expect(typed == (true, true))
        #expect(adjust.output.difference == 37580)
        #expect(model.output.rows.first?.balance == 0)
    }

    @Test
    func refusesToSaveBeforeTyping() async throws {
        let setup = try await AssetsModelTests.Setup()
        try await setup.save(.expense, 37580, on: "2026-10-10", from: setup.cash)
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let row = try #require(model.output.rows.first)
        let adjust = model.adjustModel(for: row)

        await adjust.flow.save().value
        let list = try await setup.database.entryList()

        #expect(!adjust.output.isTyped)
        #expect(!adjust.flow.output.canSave)
        #expect(adjust.output.problem == "実際の残高を入れてください")
        #expect(adjust.output.saveTitle == "合わせる")
        #expect(adjust.flow.state.outcome.value == nil)
        #expect(list.adjustments.isEmpty)
    }

    @Test
    func refusesToSaveSameAmount() async throws {
        let setup = try await AssetsModelTests.Setup()
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let row = try #require(model.output.rows.first)
        let adjust = model.adjustModel(for: row)

        for character in String(row.balance) {
            adjust.press(.digit(Int(String(character)) ?? 0))
        }

        await adjust.flow.save().value
        let list = try await setup.database.entryList()

        #expect(adjust.output.isSame)
        #expect(!adjust.flow.output.canSave)
        #expect(adjust.output.problem == "記録の残高と同じです")
        #expect(adjust.flow.state.outcome.value == nil)
        #expect(list.adjustments.isEmpty)
    }

    @Test
    func reportsChangeOnlyWhileAmountDiffersFromOpening() async throws {
        let setup = try await AssetsModelTests.Setup()
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let row = try #require(model.output.rows.first)
        let adjust = model.adjustModel(for: row)

        let opened = adjust.flow.output.isChanged
        adjust.press(.digit(5))
        let typed = adjust.flow.output.isChanged
        adjust.press(.delete)

        #expect(!opened)
        #expect(typed)
        #expect(!adjust.flow.output.isChanged)
    }

    @Test
    func describesDifference() async throws {
        let setup = try await AssetsModelTests.Setup()
        try await setup.save(.expense, 37580, on: "2026-10-10", from: setup.cash)
        let model = AssetsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let row = try #require(model.output.rows.first)
        let adjust = model.adjustModel(for: row)

        adjust.press(.digit(0))

        #expect(adjust.output.differenceText == "+¥37,580")
        #expect(adjust.output.problem == nil)
        #expect(adjust.output.saveTitle == "+¥37,580 で合わせる")
        #expect(adjust.input.icon == row.icon)
    }
}
