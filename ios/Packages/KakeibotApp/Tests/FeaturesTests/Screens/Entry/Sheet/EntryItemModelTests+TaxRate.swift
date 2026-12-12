import Core
@testable import FeatureModels
import Store
import Testing
import TestSupport

extension EntryItemModelTests {
    @Test
    func fillsSavedTaxRateOfChosenName() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.state.submodels.items.input.taxRates = ["ヨーグルト": .reduced]
        entry.addItem(name: "洗剤", amount: 398, taxRate: .standard)

        items.startAdding(in: entry)
        let started = items.state.fields.draft.taxRate
        items.choose("ヨーグルト")

        #expect(started == .standard)
        #expect(items.state.fields.draft.taxRate == .reduced)
    }

    @Test
    func fillsSavedTaxRateOfTypedName() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.state.submodels.items.input.taxRates = ["弁当": nil]
        entry.addItem(name: "洗剤", amount: 398, taxRate: .standard)

        items.startAdding(in: entry)
        items.state.fields.draft.name = " 弁当 "
        items.showAmount()

        #expect(items.state.fields.draft.taxRate == nil)
    }

    @Test
    func keepsLastRowTaxRateForUnknownName() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.state.submodels.items.input.taxRates = ["ヨーグルト": .reduced]
        entry.addItem(name: "洗剤", amount: 398, taxRate: .standard)

        items.startAdding(in: entry)
        items.choose("ヨーグルト")
        items.showName()
        items.state.fields.draft.name = "スポンジ"
        items.showAmount()

        #expect(items.state.fields.draft.taxRate == .standard)
    }

    @Test
    func prefersTaxRateOfSameNameOnReceipt() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.state.submodels.items.input.taxRates = ["ヨーグルト": .reduced]
        entry.addItem(name: "ヨーグルト", amount: 138, taxRate: .standard)
        entry.addItem(name: "弁当", amount: 540)

        items.startAdding(in: entry)
        items.choose("ヨーグルト")

        #expect(items.state.fields.draft.taxRate == .standard)
    }

    @Test
    func keepsTaxRateChosenByHand() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.state.submodels.items.input.taxRates = ["ヨーグルト": .reduced]

        items.startAdding(in: entry)
        items.choose("ヨーグルト")
        items.setTaxRate(.standard)
        items.showName()
        items.showAmount()

        #expect(items.state.fields.draft.taxRate == .standard)
    }

    @Test
    func keepsTaxRateOfEditedRowAndDiscount() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.state.submodels.items.input.taxRates = ["ヨーグルト": .reduced, "シール値引": .reduced]
        entry.addItem(name: "牛乳", amount: 198, taxRate: .standard)

        items.edit(0, in: entry)
        items.state.fields.draft.name = "ヨーグルト"
        items.showName()
        items.showAmount()
        let edited = items.state.fields.draft.taxRate
        items.startAdding(in: entry)
        items.state.fields.draft.name = "シール値引"
        items.toggleDiscount()
        items.showAmount()

        #expect(edited == .standard)
        #expect(items.state.fields.draft.taxRate == .standard)
    }

    @Test
    func showsBreakdownOnlyWhileNotInputting() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)

        let closed = items.output.showsBreakdown
        items.toggleBreakdown()
        let opened = items.output.showsBreakdown
        items.startAdding(in: entry)

        #expect(!closed)
        #expect(opened)
        #expect(!items.output.showsBreakdown)
    }

    @Test
    func finishAddsReadyDraftAndAsksBeforeDroppingUnfinishedOne() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()

        items.startAdding(in: entry)
        let blank = items.finish(in: entry)
        items.state.fields.draft.name = "パン"
        let unfinished = items.finish(in: entry)
        let asks = items.state.presented.overlay.isShowing(.discard)
        items.press(.digit(9))
        let ready = items.finish(in: entry)

        #expect(blank)
        #expect(!unfinished)
        #expect(asks)
        #expect(ready)
        #expect(entry.state.receipt.list.map(\.name) == ["パン"])
    }
}
