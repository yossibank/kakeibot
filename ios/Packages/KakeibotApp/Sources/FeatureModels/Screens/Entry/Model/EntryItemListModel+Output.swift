import Core
import Foundation

public extension EntryItemListModel {
    @MainActor
    final class Output {
        let input: Input
        let state: State

        init(
            input: Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }
}

extension EntryItemListModel {
    static let recentNameLimit = 50
    static let taxRateLimit = 200
    static let suggestionLimit = 8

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

    nonisolated static func pieceCount(
        amount: Int,
        quantity: Int
    ) -> Int {
        amount < 0 ? 0 : quantity
    }
}

public extension EntryItemListModel.Output {
    var showsSwipeHint: Bool {
        !input.swipeShown && !state.receipt.list.isEmpty
    }

    var showsReceiptGuide: Bool {
        !input.receiptGuideHidden
    }

    var freeReceiptsLeft: Int {
        max(EntryItemListModel.freeReceiptLimit - input.receiptSavedCount, 0)
    }

    func canReadReceipt(isPro: Bool) -> Bool {
        isPro || input.receiptSavedCount < EntryItemListModel.freeReceiptLimit
    }

    func taxRate(
        for name: String,
        otherwise fallback: EntryItem.TaxRate?
    ) -> EntryItem.TaxRate? {
        if let listed = state.receipt.list.last(where: { $0.name == name && $0.amount > 0 }) {
            return listed.taxRate
        }

        guard let saved = input.taxRates[name] else {
            return fallback
        }

        return saved
    }

    func nameSuggestions(for text: String) -> [String] {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            let listed = Set(state.receipt.list.map(\.name))
            let names = input.frequentNames.filter { !listed.contains($0) }
            return Array(names.prefix(EntryItemListModel.suggestionLimit))
        }

        return EntryModel.suggestions(
            from: input.recentNames,
            readings: input.readings,
            for: text,
            limit: EntryItemListModel.suggestionLimit
        )
    }
}
