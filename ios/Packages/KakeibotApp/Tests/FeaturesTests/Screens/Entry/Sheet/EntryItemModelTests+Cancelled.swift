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
        let removed = try #require(items.state.presented.cancelled.last)
        let shifted = items.state.fields.draft.editing?.index
        items.restoreLast(in: entry)

        #expect(removed.item.name == "牛乳")
        #expect(shifted == 0)
        #expect(items.state.fields.draft.isEditing(1))
        #expect(!items.output.canRestore)
        #expect(entry.state.receipt.list.map(\.name) == ["牛乳", "パン"])
    }

    @Test
    func leavesCancelledRowsOutOfLinesAndRestoresAfterNextAdd() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)
        entry.addItem(name: "パン", amount: 300)

        items.remove(0, from: entry)
        let subtotal = entry.state.receipt.totals.subtotal
        items.startAdding(in: entry)
        items.state.fields.draft.name = "卵"
        items.press(.digit(9))
        items.submit(in: entry)
        items.close()
        let lines = Self.names(of: items.output.lines)
        let count = items.output.cancelledCount
        items.restoreLast(in: entry)

        #expect(subtotal == 300)
        #expect(lines == ["パン", "卵"])
        #expect(count == 1)
        #expect(entry.state.receipt.list.map(\.name) == ["牛乳", "パン", "卵"])
        #expect(items.output.isAdded(0))
        #expect(items.state.outcome.value == .row(0))
    }

    @Test
    func restoresCancelledRowsNewestFirstToTheirPlaces() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()

        for name in ["牛乳", "パン", "卵", "洗剤", "弁当"] {
            entry.addItem(name: name, amount: 100)
        }

        items.remove(2, from: entry)
        items.remove(0, from: entry)
        items.remove(0, from: entry)
        items.remove(1, from: entry)
        let left = entry.state.receipt.list.map(\.name)
        let count = items.output.cancelledCount
        items.restoreLast(in: entry)
        let afterFirst = entry.state.receipt.list.map(\.name)
        items.remove(0, from: entry)
        items.restoreLast(in: entry)
        let afterMixed = entry.state.receipt.list.map(\.name)
        items.restoreLast(in: entry)
        let afterThird = entry.state.receipt.list.map(\.name)
        items.restoreLast(in: entry)
        items.restoreLast(in: entry)
        items.restoreLast(in: entry)

        #expect(left == ["洗剤"])
        #expect(count == 4)
        #expect(afterFirst == ["洗剤", "弁当"])
        #expect(afterMixed == ["洗剤", "弁当"])
        #expect(afterThird == ["パン", "洗剤", "弁当"])
        #expect(entry.state.receipt.list.map(\.name) == ["牛乳", "パン", "卵", "洗剤", "弁当"])
        #expect(!items.output.canRestore)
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
        items.restoreLast(in: entry)

        #expect(shifted == 1)
        #expect(items.state.fields.draft.isEditing(2))
        #expect(items.output.cancelledCount == 1)
        #expect(Self.names(of: items.output.lines) == ["パン", "卵", "入力中"])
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

    @Test
    func strikesOneRowUntilItIsRemoved() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)
        entry.addItem(name: "パン", amount: 300)

        items.strike(5, in: entry)
        let missing = items.output.isStriking
        items.strike(1, in: entry)
        items.strike(0, in: entry)
        let struck = [items.output.isStruck(0), items.output.isStruck(1)]
        items.remove(1, from: entry)

        #expect(!missing)
        #expect(struck == [false, true])
        #expect(!items.output.isStriking)
        #expect(entry.state.receipt.list.map(\.name) == ["牛乳"])
    }

    @Test
    func keepsCancelledRowsWhileRowIsStruck() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)
        entry.addItem(name: "パン", amount: 300)
        items.remove(0, from: entry)

        items.strike(0, in: entry)
        items.restoreLast(in: entry)
        let names = entry.state.receipt.list.map(\.name)
        items.remove(0, from: entry)

        #expect(names == ["パン"])
        #expect(items.state.presented.cancelled.map(\.item.name) == ["牛乳", "パン"])
        #expect(entry.state.receipt.list.isEmpty)
    }

    @Test
    func keepsRowIdsOfOtherRowsWhenRowsAreRemovedAndRestored() async throws {
        let entry = try await EntryModelTests.newModel()

        for name in ["牛乳", "パン", "卵"] {
            entry.addItem(name: name, amount: 100)
        }

        let items = entry.newItemModel()
        let before = items.output.lines.map(\.id)

        items.remove(1, from: entry)
        let afterRemove = items.output.lines.map(\.id)
        items.restoreLast(in: entry)
        let afterRestore = items.output.lines.map(\.id)

        #expect(Set(before).count == 3)
        #expect(afterRemove == [before[0], before[2]])
        #expect(afterRestore.first == before[0])
        #expect(afterRestore.last == before[2])
        #expect(!before.contains(afterRestore[1]))
        #expect(items.output.lineId(of: .row(1)) == afterRestore[1])
    }

    @Test
    func leavesItemsAloneWhenNothingIsCancelled() async throws {
        let entry = try await EntryModelTests.newModel()
        let items = entry.newItemModel()
        entry.addItem(name: "牛乳", amount: 200)
        let outcome = items.state.outcome

        items.restoreLast(in: entry)

        #expect(entry.state.receipt.list.map(\.name) == ["牛乳"])
        #expect(items.state.outcome == outcome)
        #expect(Set(items.output.lines.map(\.id)).count == 1)
    }
}

private extension EntryItemModelTests {
    static func names(of lines: [EntryItemModel.Line]) -> [String] {
        lines.map { line in
            switch line {
            case let .item(_, _, item): item.name
            case .live: "入力中"
            }
        }
    }
}
