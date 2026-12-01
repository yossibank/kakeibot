import Core
import Foundation
import Observation

public extension EntryModel {
    struct RemovedItem: Hashable, Identifiable, Sendable {
        public let id = UUID()
        public let item: EntryItem.Draft

        public internal(set) var index: Int
    }
}

public extension EntryModel {
    func newItemModel(isSlipOpen: Bool = false) -> EntryItemModel {
        EntryItemModel(entry: output, isSlipOpen: isSlipOpen, wait: dependencies.wait)
    }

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
            state.items.list.append(draft)
        }
    }

    func updateItem(
        at index: Int,
        name: String,
        quantity: Int = 1,
        amount: Int,
        taxRate: EntryItem.TaxRate? = nil
    ) {
        guard state.items.list.indices.contains(index) else {
            return
        }

        changeItems {
            state.items.list[index].name = name
            state.items.list[index].quantity = quantity
            state.items.list[index].amount = amount
            state.items.list[index].taxRate = taxRate
        }
    }

    func removeItem(at index: Int) -> EntryModel.RemovedItem? {
        guard state.items.list.indices.contains(index) else {
            return nil
        }

        let removed = EntryModel.RemovedItem(item: state.items.list[index], index: index)

        changeItems {
            state.items.list.remove(at: index)
        }

        return removed
    }

    func restoreItem(_ removed: EntryModel.RemovedItem) {
        let index = min(removed.index, state.items.list.count)

        changeItems {
            state.items.list.insert(removed.item, at: index)
        }
    }

    func setTaxIncluded(_ isIncluded: Bool) {
        changeItems {
            state.items.taxIncluded = isIncluded
        }
    }

    func markItemSwipeShown() async {
        input.itemSwipeShown = true

        do {
            try await dependencies.database.setSetting(.itemSwipeShown, to: true)
        } catch {
            report(error)
        }
    }

    func adjustToItems() {
        guard state.items.canAdjust else {
            return
        }

        state.keypad.setAmount(state.items.totals.total)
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

private extension EntryModel {
    func changeItems(_ change: () -> Void) {
        let amount = state.keypad.calculator.amount
        let follows = amount == 0 || amount - state.items.totals.total == 0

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

    var showsItemSwipeHint: Bool {
        !input.itemSwipeShown && !state.items.list.isEmpty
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
