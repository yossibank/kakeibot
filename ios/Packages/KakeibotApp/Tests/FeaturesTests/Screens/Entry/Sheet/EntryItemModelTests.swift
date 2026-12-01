import Core
@testable import FeatureModels
import Store
import Testing
import TestSupport

@MainActor
struct EntryItemModelTests {
    @Test
    func startsNextDraftWithLastTaxRate() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel(isSlipOpen: true)
        entry.addItem(name: "牛乳", amount: 200, taxRate: .reduced)
        items.state.fields.draft.name = "パン"

        items.reset(for: entry)

        #expect(items.state.presented.isSlipOpen)
        #expect(items.state.fields.draft.name.isEmpty)
        #expect(items.state.fields.draft.taxRate == .reduced)
        #expect(items.state.fields.draft.editing == nil)
    }

    @Test
    func fillsDraftFromEditedItem() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "卵", quantity: 3, amount: 600, taxRate: .reduced)

        items.edit(0, in: entry)
        let draft = items.state.fields.draft
        items.edit(4, in: entry)

        #expect(draft.name == "卵")
        #expect(draft.unit.amount == 200)
        #expect(draft.quantityValue == 3)
        #expect(draft.taxRate == .reduced)
        #expect(draft.isEditing(0))
        #expect(draft.canSubmit)
        #expect(items.state.fields.draft == draft)
        #expect(items.state.presented.isSlipOpen)
        #expect(items.state.presented.step == .amount)
    }

    @Test
    func keepsReadAmountUntilPriceChanges() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "割引セット", quantity: 3, amount: 100)

        items.edit(0, in: entry)
        let kept = items.state.fields.draft
        items.press(.digit(5))

        #expect(kept.lineQuantity == 3)
        #expect(kept.lineAmount == 100)
        #expect(items.state.fields.draft.lineQuantity == 1)
        #expect(items.state.fields.draft.lineAmount == 5)
    }

    @Test
    func addsItemFromDraft() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        items.state.fields.draft.name = " パン "
        items.state.fields.draft.taxRate = .standard
        items.press(.digit(2))
        items.press(.doubleZero)

        items.add(to: entry)

        #expect(entry.state.items.list.map(\.name) == ["パン"])
        #expect(entry.state.items.list.map(\.amount) == [200])
        #expect(entry.state.items.list.map(\.taxRate) == [.standard])
    }

    @Test
    func turnsDiscountNegative() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        items.state.fields.draft.name = "値引"
        items.press(.digit(5))
        items.press(.doubleZero)

        items.toggleDiscount()

        #expect(items.state.fields.draft.isDiscount)
        #expect(items.state.fields.draft.lineAmount == -500)
    }

    @Test
    func refusesDraftWithoutNameOrPrice() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()

        items.state.fields.draft.name = "  "
        items.press(.digit(5))
        let unnamed = items.output.canSubmit
        items.reset(for: entry)
        items.state.fields.draft.name = "パン"
        let unpriced = items.output.canSubmit
        items.press(.digit(5))

        #expect(!unnamed)
        #expect(!unpriced)
        #expect(items.output.canSubmit)
    }

    @Test
    func updatesEditedItem() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)
        entry.addItem(name: "パン", amount: 300)
        items.edit(1, in: entry)
        items.state.fields.draft.name = "食パン"
        items.press(.clear)
        items.press(.digit(1))
        items.press(.digit(5))
        items.press(.digit(0))

        items.submit(in: entry)

        #expect(entry.state.items.list.map(\.name) == ["牛乳", "食パン"])
        #expect(entry.state.items.list.map(\.amount) == [200, 150])
        #expect(items.state.presented.isSlipOpen)
    }

    @Test
    func followsEditedRowWhenRowsAreRemovedAndRestored() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)
        entry.addItem(name: "パン", amount: 300)
        items.edit(1, in: entry)

        items.remove(0, from: entry)
        let removed = try #require(items.state.presented.cancelled)
        let shifted = items.state.fields.draft.editing?.index
        items.restore(in: entry)

        #expect(removed.item.name == "牛乳")
        #expect(shifted == 0)
        #expect(items.state.fields.draft.isEditing(1))
        #expect(items.state.presented.cancelled == nil)
        #expect(entry.state.items.list.map(\.name) == ["牛乳", "パン"])
    }

    @Test
    func keepsCancelledRowInPlaceUntilNextAdd() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)
        entry.addItem(name: "パン", amount: 300)

        items.remove(0, from: entry)
        let lines = items.output.lines
        let subtotal = entry.output.itemTotals.subtotal
        items.startAdding(in: entry)
        items.state.fields.draft.name = "卵"
        items.press(.digit(9))
        items.submit(in: entry)

        #expect(lines.map(\.id).first?.hasPrefix("cancelled-") == true)
        #expect(lines.count == 2)
        #expect(subtotal == 300)
        #expect(items.state.presented.cancelled == nil)
        #expect(entry.state.items.list.map(\.name) == ["パン", "卵"])
    }

    @Test
    func closesSlipWhenEditedRowIsRemoved() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)
        items.edit(0, in: entry)

        items.remove(0, from: entry)

        #expect(!items.state.presented.isSlipOpen)
        #expect(items.state.fields.draft.editing == nil)
        #expect(items.state.presented.cancelled?.item.name == "牛乳")
    }

    @Test
    func movesBetweenNameAndAmountSteps() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()

        items.startAdding(in: entry)
        items.showAmount()
        let unnamed = items.state.presented.step
        items.state.fields.draft.name = "パン"
        items.showAmount()
        let named = items.state.presented.step
        items.showName()

        #expect(items.state.presented.isSlipOpen)
        #expect(unnamed == .name)
        #expect(named == .amount)
        #expect(items.state.presented.step == .name)
        #expect(items.output.lines == [.live])
    }

    @Test
    func finishesOnlyFromBlankNewRow() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)

        items.startAdding(in: entry)
        let blank = (items.output.canFinish, items.output.canShowAmount, items.output.stepTitle)
        items.state.fields.draft.name = "パン"
        let named = (items.output.canFinish, items.output.canShowAmount, items.output.stepTitle)
        items.edit(0, in: entry)
        items.showName()
        items.state.fields.draft.name = ""

        #expect(blank == (true, false, "完了"))
        #expect(named == (false, true, "次へ"))
        #expect(!items.output.canFinish)
        #expect(!items.output.canShowAmount)
        #expect(items.output.stepTitle == "次へ")
    }

    @Test
    func showsQuantityAndUnitOfLiveRow() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()

        items.startAdding(in: entry)
        let unpriced = items.output.liveQuantityText
        items.press(.digit(1))
        items.press(.digit(3))
        items.press(.digit(8))
        items.changeQuantity(by: 2)

        #expect(unpriced == "1 × ¥—")
        #expect(items.output.liveQuantityText == "3 × ¥138")
    }

    @Test
    func startsNextNameStepAfterAdding() async throws {
        let entry = try await EntryModelTests.newModel()
        let clock = ManualWait()
        let items = EntryItemModel(entry: entry.output, isSlipOpen: false, wait: clock.wait)
        items.startAdding(in: entry)
        items.choose("パン")
        items.press(.digit(3))
        items.press(.doubleZero)

        items.submit(in: entry)
        let added = items.output.isAdded(0)
        await ObservationWait.until { clock.isSleeping }
        clock.advance(by: EntryItemModel.addedDuration)
        await ObservationWait.until { items.state.notices.added.current == nil }

        #expect(added)
        #expect(items.state.presented.isSlipOpen)
        #expect(items.state.presented.step == .name)
        #expect(items.state.fields.draft.name.isEmpty)
        #expect(items.state.outcome.value == .live)
        #expect(entry.state.items.list.map(\.amount) == [300])
    }

    @Test
    func countsDraftInLiveSubtotal() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)
        items.startAdding(in: entry)
        items.state.fields.draft.name = "パン"
        let unpriced = (items.output.liveSubtotal, items.output.liveCount)
        items.press(.digit(3))
        items.press(.doubleZero)
        items.changeQuantity(by: 1)
        let adding = (items.output.liveSubtotal, items.output.liveCount)
        items.edit(0, in: entry)
        items.changeQuantity(by: 2)

        #expect(unpriced == (200, 1))
        #expect(adding == (800, 3))
        #expect(items.output.liveSubtotal == 600)
        #expect(items.output.liveCount == 3)
    }

    @Test
    func cyclesTaxRateAndKeepsQuantityAboveZero() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()

        let rates = (0..<3).map { _ in
            items.cycleTaxRate()
            return items.state.fields.draft.taxRate
        }
        items.changeQuantity(by: -3)

        #expect(rates == [.reduced, .standard, nil])
        #expect(items.state.fields.draft.quantityValue == 1)
    }

    @Test
    func marksReducedItemsOnlyWhenRatesAreMixed() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200, taxRate: .reduced)
        let single = items.output.marksReduced
        entry.addItem(name: "洗剤", amount: 400, taxRate: .standard)

        #expect(!single)
        #expect(items.output.marksReduced)
        #expect(items.output.isReduced(entry.state.items.list[0]))
        #expect(!items.output.isReduced(entry.state.items.list[1]))
    }

    @Test
    func showsSwipeHintOnlyOnce() async throws {
        let setup = try await EntryModelTests.Setup()
        let clock = ManualWait()
        let entry = EntryModel(
            parts: ScreenParts(database: setup.database, clock: .system, wait: clock.wait),
            date: setup.date
        )
        await entry.load()
        entry.addItem(name: "牛乳", amount: 200)
        let items = entry.newItemModel()

        let hint = Task {
            await items.showSwipeHint(in: entry)
        }
        await ObservationWait.until { clock.isSleeping }
        clock.advance(by: EntryItemModel.swipeHintDelay)
        await hint.value
        let peeking = items.output.isPeeking(0)
        clock.advance(by: EntryItemModel.swipeHintDuration)
        await ObservationWait.until { items.state.notices.swipeHint.current == nil }
        let saved = try await setup.database.setting(.itemSwipeShown)
        let next = EntryModel(parts: .system(setup.database), date: setup.date)
        await next.load()
        next.addItem(name: "牛乳", amount: 200)

        #expect(peeking)
        #expect(saved)
        #expect(!next.output.showsItemSwipeHint)
    }

    @Test
    func skipsSwipeHintWhenSlipOpensWhileWaiting() async throws {
        let setup = try await EntryModelTests.Setup()
        let clock = ManualWait()
        let entry = EntryModel(
            parts: ScreenParts(database: setup.database, clock: .system, wait: clock.wait),
            date: setup.date
        )
        await entry.load()
        entry.addItem(name: "牛乳", amount: 200)
        let items = entry.newItemModel()

        let hint = Task {
            await items.showSwipeHint(in: entry)
        }
        await ObservationWait.until { clock.isSleeping }
        items.startAdding(in: entry)
        clock.advance(by: EntryItemModel.swipeHintDelay)
        await hint.value
        let saved = try await setup.database.setting(.itemSwipeShown)

        #expect(items.state.notices.swipeHint.current == nil)
        #expect(!saved)
    }

    @Test
    func asksToScrollOnlyToExistingRows() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)

        items.scroll(to: 3, in: entry)
        let missing = items.state.outcome
        items.scroll(to: 0, in: entry)
        let first = items.state.outcome
        items.scroll(to: 0, in: entry)

        #expect(missing.value == nil)
        #expect(first.value == .row(0))
        #expect(items.state.outcome != first)
    }
}
