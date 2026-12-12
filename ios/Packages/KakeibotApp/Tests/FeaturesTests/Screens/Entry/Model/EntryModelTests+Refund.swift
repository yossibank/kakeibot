import Core
@testable import FeatureModels
import Foundation
import Store
import Testing

extension EntryModelTests {
    @Test
    func savesRefundEnteredOnItsDeck() async throws {
        let setup = try await Setup()
        let model = try await Self.refundModel(setup)

        let change = try #require(await model.save())

        #expect(model.output.refundText == "¥1,500（自分の分 ¥500）")
        #expect(change.entry.amount == 2000)
        #expect(change.entry.refundAmount == 1500)
    }

    @Test
    func blocksRefundOverAmount() async throws {
        let setup = try await Setup()
        let model = try await Self.refundModel(setup)

        model.press(.digit(0))

        #expect(!model.output.canSave)
        #expect(model.output.saveTitle == "戻る額が払った額を超えています")
    }

    @Test
    func clearsRefundAndReturnsToAmount() async throws {
        let setup = try await Setup()
        let model = try await Self.refundModel(setup)

        model.clearRefund()

        #expect(model.output.refund == 0)
        #expect(!model.output.showsRefund)
        #expect(model.output.amount == 2000)
        #expect(model.state.keypad.target == .amount)
    }

    @Test
    func offersRefundOnlyForExpense() async throws {
        let setup = try await Setup()
        let model = try await Self.refundModel(setup)

        model.select(.income)

        #expect(model.output.refund == 0)
        #expect(!model.output.offersRefund)
        #expect(!model.output.showsRefund)
    }

    @Test
    func returnsToAmountWhenRecordingAgain() async throws {
        let setup = try await Setup()
        let change = try #require(await Self.refundModel(setup).save())

        let model = EntryModel(
            parts: .system(setup.database),
            editing: change.entry.id,
            date: change.entry.date
        )

        await model.load()
        model.show(.refund)

        await model.recordAgain()

        #expect(model.state.presented.screen.deck == .amount)
        #expect(model.state.keypad.target == .amount)
        #expect(model.output.refund == 0)
    }

    @Test
    func loadsRefundOfEditedEntry() async throws {
        let setup = try await Setup()
        let change = try #require(await Self.refundModel(setup).save())

        let model = EntryModel(
            parts: .system(setup.database),
            editing: change.entry.id,
            date: change.entry.date
        )

        await model.load()

        #expect(model.output.refund == 1500)
        #expect(!model.output.isChanged)
    }
}

private extension EntryModelTests {
    static func refundModel(_ setup: Setup) async throws -> EntryModel {
        let date = try #require(LocalDate("2026-10-12"))
        let model = EntryModel(parts: .system(setup.database), date: date)
        await model.load()

        for key in [AmountCalculator.Key.digit(2), .digit(0), .doubleZero] {
            model.press(key)
        }

        model.show(.refund)

        for key in [AmountCalculator.Key.digit(1), .digit(5), .doubleZero] {
            model.press(key)
        }

        return model
    }
}
