import Core
@testable import FeatureModels
import Store
import Testing
import TestSupport

extension EntryItemModelTests {
    @Test
    func followsEditedRowWhenRowsAreRemovedAndRestored() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)
        entry.addItem(name: "パン", amount: 300)
        items.edit(1, in: entry)

        items.remove(0, from: entry)
        let removed = try #require(items.state.presented.cancelled.first)
        let shifted = items.state.fields.draft.editing?.index
        items.restore(removed.id, in: entry)

        #expect(removed.item.name == "牛乳")
        #expect(shifted == 0)
        #expect(items.state.fields.draft.isEditing(1))
        #expect(items.state.presented.cancelled.isEmpty)
        #expect(entry.state.items.list.map(\.name) == ["牛乳", "パン"])
    }

    @Test
    func keepsCancelledRowsInPlaceAfterNextAdd() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)
        entry.addItem(name: "パン", amount: 300)

        items.remove(0, from: entry)
        let subtotal = entry.output.itemTotals.subtotal
        items.startAdding(in: entry)
        items.state.fields.draft.name = "卵"
        items.press(.digit(9))
        items.submit(in: entry)
        items.close()

        #expect(subtotal == 300)
        #expect(Self.names(of: items.output.lines) == ["取消 牛乳", "パン", "卵"])
        #expect(entry.state.items.list.map(\.name) == ["パン", "卵"])
    }

    @Test
    func restoresCancelledRowsToTheirPlacesInAnyOrder() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()

        for name in ["牛乳", "パン", "卵", "洗剤", "弁当"] {
            entry.addItem(name: name, amount: 100)
        }

        items.remove(2, from: entry)
        items.remove(0, from: entry)
        items.remove(0, from: entry)
        items.remove(1, from: entry)
        let cancelled = Self.names(of: items.output.lines)
        let ids = items.state.presented.cancelled.map(\.id)
        items.restore(ids[1], in: entry)
        let afterFirst = Self.names(of: items.output.lines)
        items.restore(ids[3], in: entry)
        items.remove(1, from: entry)
        let afterMixed = Self.names(of: items.output.lines)

        for removed in items.state.presented.cancelled {
            items.restore(removed.id, in: entry)
        }

        #expect(cancelled == ["取消 牛乳", "取消 パン", "取消 卵", "洗剤", "取消 弁当"])
        #expect(afterFirst == ["取消 牛乳", "パン", "取消 卵", "洗剤", "取消 弁当"])
        #expect(afterMixed == ["取消 牛乳", "パン", "取消 卵", "取消 洗剤", "弁当"])
        #expect(entry.state.items.list.map(\.name) == ["牛乳", "パン", "卵", "洗剤", "弁当"])
        #expect(items.state.presented.cancelled.isEmpty)
    }

    @Test
    func followsEditedRowWhileOtherRowsStayCancelled() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()

        for name in ["牛乳", "パン", "卵", "洗剤"] {
            entry.addItem(name: name, amount: 100)
        }

        items.edit(3, in: entry)
        items.remove(0, from: entry)
        items.remove(1, from: entry)
        let shifted = items.state.fields.draft.editing?.index
        let first = try #require(items.state.presented.cancelled.first)
        items.restore(first.id, in: entry)

        #expect(shifted == 1)
        #expect(items.state.fields.draft.isEditing(2))
        #expect(Self.names(of: items.output.lines) == ["牛乳", "パン", "取消 卵", "入力中"])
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
        #expect(items.state.presented.cancelled.map(\.item.name) == ["牛乳"])
    }
}

private extension EntryItemModelTests {
    static func names(of lines: [EntryItemModel.Line]) -> [String] {
        lines.map { line in
            switch line {
            case let .item(_, item): item.name
            case let .cancelled(removed): "取消 \(removed.item.name)"
            case .live: "入力中"
            }
        }
    }
}
