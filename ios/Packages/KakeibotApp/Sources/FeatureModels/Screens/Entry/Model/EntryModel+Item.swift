import Core
import Foundation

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
