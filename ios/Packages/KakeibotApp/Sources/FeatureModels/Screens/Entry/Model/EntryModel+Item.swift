import Core
import Foundation
import Observation

public extension EntryModel {
    struct RemovedItem: Hashable {
        public let id = UUID()
        public let index: Int
        public let item: EntryItem.Draft
    }
}

public extension EntryModel {
    func newItemModel(isSlipOpen: Bool = false) -> EntryItemModel {
        EntryItemModel(isSlipOpen: isSlipOpen, wait: dependencies.wait)
    }

    func addItem(
        name: String,
        quantity: Int = 1,
        amount: Int,
        taxRate: EntryItem.TaxRate? = nil
    ) {
        state.addItem(name: name, quantity: quantity, amount: amount, taxRate: taxRate)
    }

    func updateItem(
        at index: Int,
        name: String,
        quantity: Int = 1,
        amount: Int,
        taxRate: EntryItem.TaxRate? = nil
    ) {
        state.updateItem(
            at: index,
            name: name,
            quantity: quantity,
            amount: amount,
            taxRate: taxRate
        )
    }

    func removeItem(at index: Int) -> EntryModel.RemovedItem? {
        state.removeItem(at: index)
    }

    func restoreItem(_ removed: EntryModel.RemovedItem) {
        state.restoreItem(removed)
    }

    func setTaxIncluded(_ isIncluded: Bool) {
        state.setTaxIncluded(isIncluded)
    }

    func adjustToItems() {
        state.adjustToItems()
    }
}

extension EntryModel {
    static let itemSuggestionLimit = 8

    public static func quantityText(for item: EntryItem.Draft) -> String? {
        guard item.quantity > 1 else {
            return nil
        }

        let price = unitPrice(of: item)

        return price.quantity > 1
            ? "\(price.quantity) × \(Yen.text(price.unit))"
            : "×\(item.quantity)"
    }

    public nonisolated static func unitPrice(of item: EntryItem
        .Draft) -> (unit: Int, quantity: Int) {
        guard
            item.quantity > 1,
            item.amount % item.quantity == 0
        else {
            return (item.amount, 1)
        }

        return (item.amount / item.quantity, item.quantity)
    }

    static func itemNames(of items: [EntryItem.Draft]) -> String {
        items.map(\.trimmedName).joined(separator: "・")
    }
}

extension EntryModel.State {
    func addItem(
        name: String,
        quantity: Int = 1,
        amount: Int,
        taxRate: EntryItem.TaxRate? = nil
    ) {
        let draft = EntryItem.Draft(
            name: name,
            quantity: quantity,
            amount: amount,
            taxRate: taxRate
        )

        changeItems {
            items.list.append(draft)
        }
    }

    func updateItem(
        at index: Int,
        name: String,
        quantity: Int = 1,
        amount: Int,
        taxRate: EntryItem.TaxRate? = nil
    ) {
        guard items.list.indices.contains(index) else {
            return
        }

        changeItems {
            items.list[index].name = name
            items.list[index].quantity = quantity
            items.list[index].amount = amount
            items.list[index].taxRate = taxRate
        }
    }

    func removeItem(at index: Int) -> EntryModel.RemovedItem? {
        guard items.list.indices.contains(index) else {
            return nil
        }

        let removed = EntryModel.RemovedItem(index: index, item: items.list[index])

        changeItems {
            items.list.remove(at: index)
        }

        return removed
    }

    func restoreItem(_ removed: EntryModel.RemovedItem) {
        let index = min(removed.index, items.list.count)

        changeItems {
            items.list.insert(removed.item, at: index)
        }
    }

    func setTaxIncluded(_ isIncluded: Bool) {
        changeItems {
            items.taxIncluded = isIncluded
        }
    }

    func adjustToItems() {
        guard items.canAdjust else {
            return
        }

        keypad.setAmount(items.totals.total)
    }
}

private extension EntryModel.State {
    func changeItems(_ change: () -> Void) {
        let amount = keypad.calculator.amount
        let follows = amount == 0 || amount - items.totals.total == 0

        change()

        if follows {
            adjustToItems()
        }
    }
}

public extension EntryModel.Output {
    var showsItems: Bool {
        state.fields.type != .transfer
    }

    var itemTotals: EntryItemTotal {
        state.items.totals
    }

    var itemTotal: Int {
        itemTotals.total
    }

    var itemAdjustment: Int {
        amount - itemTotal
    }

    var itemCount: Int {
        state.items.list.reduce(0) { $0 + $1.quantity }
    }

    var hasItemAdjustment: Bool {
        !state.items.list.isEmpty && itemAdjustment != 0
    }

    var canAdjustToItems: Bool {
        state.items.canAdjust
    }

    var showsReceipt: Bool {
        showsItems && state.keypad.target == .amount
    }

    var showsReceiptGuide: Bool {
        !input.receiptGuideHidden
    }

    var freeReceiptsLeft: Int {
        max(EntryModel.freeReceiptLimit - input.receiptSavedCount, 0)
    }

    var suspectItemIndices: Set<Int> {
        let items = state.items.list

        guard items.contains(where: { $0.readName != nil }) else {
            return []
        }

        return Set(ReceiptSuspect.indices(of: items, difference: itemAdjustment))
    }

    func canReadReceipt(isPro: Bool) -> Bool {
        isPro || input.receiptSavedCount < EntryModel.freeReceiptLimit
    }

    func itemNameSuggestions(for text: String) -> [String] {
        EntryModel.suggestions(
            from: input.recentItemNames,
            readings: input.readings,
            for: text,
            limit: EntryModel.itemSuggestionLimit
        )
    }
}
