import Core
@testable import FeatureModels
import Store
import Testing
import TestSupport

extension EntryItemModelTests {
    @Test
    func asksStoreBeforeFirstItem() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()

        items.startAdding(in: entry)
        let first = items.state.presented.step
        let hidesLive = items.output.lines.isEmpty
        items.showName()

        #expect(first == .store)
        #expect(hidesLive)
        #expect(items.state.presented.step == .name)
        #expect(items.output.lines == [.live])
    }

    @Test
    func skipsStoreOnceReceiptHasStoreOrItems() async throws {
        let named = try await EntryModelTests.newModel()
        named.state.fields.store = "スーパー"
        let filled = try await EntryModelTests.newModel()
        filled.addItem(name: "牛乳", amount: 200)
        let namedItems = named.newItemModel()
        let filledItems = filled.newItemModel()

        namedItems.startAdding(in: named)
        filledItems.startAdding(in: filled)

        #expect(namedItems.state.presented.step == .name)
        #expect(filledItems.state.presented.step == .name)
    }

    @Test
    func returnsToStoreOnlyWhileAdding() async throws {
        let entry = try await EntryModelTests.newModel()
        entry.addItem(name: "牛乳", amount: 200)
        let items = entry.newItemModel()

        items.startAdding(in: entry)
        items.showStore()
        let adding = items.state.presented.step
        items.edit(0, in: entry)
        items.showStore()

        #expect(adding == .store)
        #expect(items.state.presented.step == .amount)
    }
}
