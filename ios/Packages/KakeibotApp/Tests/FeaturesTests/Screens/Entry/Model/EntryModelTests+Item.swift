import Core
@testable import FeatureModels
@testable import Features
import Foundation
import Store
import Testing

extension EntryModelTests {
    @Test
    func savesItemsWithEntry() async throws {
        let setup = try await Setup()
        let model = EntryModel(parts: .system(setup.database), date: setup.date)
        await model.load()
        model.addItem(name: "牛乳", amount: 400)

        let change = await model.save()
        let entryId = try #require(change?.entry.id)
        let items = try await setup.database.entryItems(of: entryId)

        #expect(change?.entry.amount == 400)
        #expect(items.map(\.name) == ["牛乳"])
        #expect(items.map(\.amount) == [400])
    }

    @Test
    func followsItemTotalWhileNoDifference() async throws {
        let setup = try await Setup()
        let model = EntryModel(parts: .system(setup.database), date: setup.date)
        await model.load()

        model.addItem(name: "牛乳", amount: 396)
        model.addItem(name: "パン", amount: 250)
        let followed = model.output.amount
        model.updateItem(at: 1, name: "パン", amount: 200)
        let updated = model.output.amount

        #expect(followed == 646)
        #expect(updated == 596)

        model.press(.digit(9))
        model.addItem(name: "卵", amount: 100)

        #expect(model.output.amount == 9)
        #expect(model.output.itemAdjustment == -687)

        model.adjustToItems()

        #expect(model.output.amount == 696)
    }

    @Test
    func restoresRemovedItemInPlace() async throws {
        let setup = try await Setup()
        let model = EntryModel(parts: .system(setup.database), date: setup.date)
        await model.load()
        model.addItem(name: "牛乳", amount: 396)
        model.addItem(name: "パン", amount: 250)

        let removed = try #require(model.removeItem(at: 0))
        let afterRemove = model.output.amount
        model.restoreItem(removed)

        #expect(afterRemove == 250)
        #expect(model.state.receipt.list.map(\.name) == ["牛乳", "パン"])
        #expect(model.output.amount == 646)
    }

    @Test
    func loadsItemsWhenEditing() async throws {
        let setup = try await Setup()
        let entry = try await setup.saveEntry(amount: 500)
        let draft = EntryItem.Draft(name: "パン", amount: 250)
        var edited = EntryDraft(entry)
        edited.items = [draft]
        try await setup.database.saveEntry(edited, editing: entry.id, at: Date())
        let model = EntryModel(
            parts: .system(setup.database),
            editing: entry.id,
            date: setup.date
        )

        await model.load()
        let loaded = model.state.receipt.list
        let unchanged = model.output.isChanged
        _ = model.removeItem(at: 0)

        #expect(loaded == [draft])
        #expect(!unchanged)
        #expect(model.output.isChanged)
        #expect(model.output.amount == 500)
    }

    @Test
    func followsItemTotalWithTax() async throws {
        let setup = try await Setup()
        let model = EntryModel(parts: .system(setup.database), date: setup.date)
        await model.load()

        model.addItem(name: "牛乳", quantity: 2, amount: 396, taxRate: .reduced)
        model.addItem(name: "食パン", amount: 250, taxRate: .reduced)
        model.addItem(name: "洗剤", amount: 398, taxRate: .standard)
        model.addItem(name: "弁当", amount: 540)

        #expect(model.state.receipt.totals.subtotal == 1584)
        #expect(model.state.receipt.totals.taxes.map(\.amount) == [51, 39])
        #expect(model.output.amount == 1674)
        #expect(model.output.itemAdjustment == 0)
    }

    @Test
    func keepsAmountWhenItemTotalIsNegative() async throws {
        let setup = try await Setup()
        let model = EntryModel(parts: .system(setup.database), date: setup.date)
        await model.load()
        model.press(.digit(5))
        model.addItem(name: "値引", amount: -30)

        model.adjustToItems()

        #expect(!model.state.receipt.canAdjust)
        #expect(model.output.amount == 5)
    }

    @Test
    func countsItemsWithQuantity() async throws {
        let setup = try await Setup()
        let model = EntryModel(parts: .system(setup.database), date: setup.date)
        await model.load()
        model.addItem(name: "牛乳", quantity: 2, amount: 396)
        model.addItem(name: "パン", amount: 250)

        let matched = model.output.hasItemAdjustment
        model.press(.digit(9))

        #expect(model.state.receipt.count == 3)
        #expect(!matched)
        #expect(model.output.hasItemAdjustment)
    }

    @Test
    func skipsDiscountsInItemCount() async throws {
        let setup = try await Setup()
        let model = EntryModel(parts: .system(setup.database), date: setup.date)
        await model.load()
        model.addItem(name: "牛乳", quantity: 2, amount: 396)
        model.addItem(name: "値引", amount: -30)
        let items = model.newItemModel()
        items.startAdding(in: model)
        items.choose("割引券")
        items.press(.digit(5))
        items.press(.digit(0))
        let priced = items.output.liveCount
        items.toggleDiscount()

        #expect(model.state.receipt.count == 2)
        #expect(priced == 3)
        #expect(items.output.liveCount == 2)
    }

    @Test
    func editsStoreAsFirstMemoLine() async throws {
        let setup = try await Setup()
        let model = EntryModel(parts: .system(setup.database), date: setup.date)
        await model.load()

        model.state.fields.store = "青葉"
        let added = model.state.fields.memo

        model.state.fields.memo = "若葉\n特売"
        model.state.fields.store = "青葉\n本店"

        #expect(added == "青葉")
        #expect(model.state.fields.memo == "青葉 本店\n特売")
        #expect(model.state.fields.store == "青葉 本店")
    }

    @Test
    func suggestsRecentItemNames() async throws {
        let setup = try await Setup()
        let entry = try await setup.saveEntry(amount: 500)
        var edited = EntryDraft(entry)
        edited.items = [
            EntryItem.Draft(name: "牛乳", amount: 200),
            EntryItem.Draft(name: "低脂肪乳", amount: 200),
            EntryItem.Draft(name: "パン", amount: 100)
        ]
        try await setup.database.saveEntry(edited, editing: entry.id, at: Date())
        let model = EntryModel(parts: .system(setup.database), date: setup.date)
        await model.load()

        let all = model.output.items.nameSuggestions(for: " ")
        let milk = model.output.items.nameSuggestions(for: "乳")
        let exact = model.output.items.nameSuggestions(for: "パン")

        #expect(Set(all) == ["牛乳", "低脂肪乳", "パン"])
        #expect(Set(milk) == ["牛乳", "低脂肪乳"])
        #expect(exact.isEmpty)
    }

    @Test
    func suggestsFrequentItemNamesWhenBlank() async throws {
        let setup = try await Setup()
        let batches = [["卵", "牛乳"], ["牛乳", "パン"], ["パン"], ["パン", "納豆"]]

        for (offset, names) in batches.enumerated() {
            let entry = try await setup.saveEntry(amount: 500)
            var edited = EntryDraft(entry)
            edited.items = names.map { EntryItem.Draft(name: $0, amount: 100) }

            let now = Date(timeIntervalSince1970: 1_791_000_000 + TimeInterval(offset * 60))
            try await setup.database.saveEntry(edited, editing: entry.id, at: now)
        }

        let model = EntryModel(parts: .system(setup.database), date: setup.date)
        await model.load()
        let blank = model.output.items.nameSuggestions(for: "")
        model.addItem(name: "牛乳", amount: 200)

        #expect(blank == ["パン", "牛乳", "納豆", "卵"])
        #expect(model.output.items.nameSuggestions(for: " ") == ["パン", "納豆", "卵"])
        #expect(model.output.items.nameSuggestions(for: "乳") == ["牛乳"])
    }

    @Test
    func narrowsSuggestionsByTypedText() {
        let recent = ["業務スーパー", "ランチ", "ｽｰﾊﾟｰ", "スーパー玉出", "スーパー"]

        let empty = EntryModel.suggestions(from: recent, for: " ", limit: 2)
        let typed = EntryModel.suggestions(from: recent, for: "すー", limit: 6)
        let exact = EntryModel.suggestions(from: recent, for: "スーパー", limit: 6)

        #expect(empty == ["業務スーパー", "ランチ"])
        #expect(typed == ["ｽｰﾊﾟｰ", "スーパー玉出", "スーパー", "業務スーパー"])
        #expect(exact == ["ｽｰﾊﾟｰ", "スーパー玉出", "業務スーパー"])
    }

    @Test
    func suggestsKanjiByReading() {
        let recent = ["コンビニ", "昼食", "大根と人参", "電車", "シャツ", "歯医者"]

        let lunch = EntryModel.suggestions(from: recent, for: "ちゅう", limit: 6)
        let radish = EntryModel.suggestions(from: recent, for: "にんじん", limit: 6)
        let tooth = EntryModel.suggestions(from: recent, for: "は", limit: 6)

        #expect(lunch == ["昼食"])
        #expect(radish == ["大根と人参"])
        #expect(tooth == ["歯医者"])
    }

    @Test
    func showsRecentWhenNothingMatches() {
        let recent = ["コンビニ", "昼食", "ランチ"]

        let none = EntryModel.suggestionsOrRecent(from: recent, for: "ぴざ", limit: 2)
        let typed = EntryModel.suggestionsOrRecent(from: recent, for: "ランチ", limit: 6)
        let items = EntryModel.suggestions(from: recent, for: "ぴざ", limit: 2)

        #expect(none == ["コンビニ", "昼食"])
        #expect(typed == ["コンビニ", "昼食"])
        #expect(items.isEmpty)
    }

    @Test
    func showsQuantityOnlyWhenMany() {
        let pair = EntryItem.Draft(name: "牛乳", quantity: 2, amount: 396)
        let uneven = EntryItem.Draft(name: "卵", quantity: 3, amount: 200)
        let single = EntryItem.Draft(name: "パン", amount: 250)

        #expect(EntryItemListModel.quantityText(for: pair) == "2 × ¥198")
        #expect(EntryItemListModel.quantityText(for: uneven) == "×3")
        #expect(EntryItemListModel.quantityText(for: single) == nil)
    }

    @Test
    func splitsAmountIntoUnitPrice() {
        let pair = EntryItem.Draft(name: "牛乳", quantity: 2, amount: 396)
        let odd = EntryItem.Draft(name: "卵", quantity: 3, amount: 100)
        let pairPrice = EntryItemListModel.unitPrice(of: pair)
        let oddPrice = EntryItemListModel.unitPrice(of: odd)

        #expect(pairPrice.unit == 198)
        #expect(pairPrice.quantity == 2)
        #expect(oddPrice.unit == 100)
        #expect(oddPrice.quantity == 1)
    }
}
