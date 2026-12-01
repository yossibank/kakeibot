import Core
import Observation

public extension EntryItemModel {
    @MainActor
    final class Output {
        let state: State
        let entry: EntryModel.Output

        init(
            state: State,
            entry: EntryModel.Output
        ) {
            self.state = state
            self.entry = entry
        }
    }

    enum Line: Hashable, Identifiable, Sendable {
        case item(index: Int, item: EntryItem.Draft)
        case cancelled(EntryModel.RemovedItem)
        case live
    }
}

public extension EntryItemModel.Output {
    var isInputting: Bool {
        state.presented.isSlipOpen
    }

    var lines: [EntryItemModel.Line] {
        let draft = state.fields.draft
        let cancelled = state.presented.cancelled
        var lines: [EntryItemModel.Line] = []

        for (index, item) in items.enumerated() {
            lines += cancelled.filter { $0.index == index }.map { .cancelled($0) }

            if isInputting, draft.isEditing(index) {
                lines.append(.live)
            } else {
                lines.append(.item(index: index, item: item))
            }
        }

        lines += cancelled.filter { $0.index >= items.count }.map { .cancelled($0) }

        if isInputting, draft.editing == nil {
            lines.append(.live)
        }

        return lines
    }

    var liveTotal: Int {
        guard entry.amount == 0 || entry.amount == entry.itemTotal else {
            return entry.amount
        }

        let total = EntryItemTotal(liveItems, taxIncluded: entry.state.items.taxIncluded).total

        return (0...AmountCalculator.maxValue).contains(total) ? total : entry.amount
    }

    var liveCount: Int {
        let draft = state.fields.draft
        let count = entry.itemCount

        if let edited = editedItem {
            return count - edited.quantity + draft.lineQuantity
        }

        return count + (draft.canSubmit ? draft.lineQuantity : 0)
    }

    var marksReduced: Bool {
        Set(items.map(\.taxRate)).count > 1 && items.contains { $0.taxRate == .reduced }
    }

    var canSubmit: Bool {
        state.fields.draft.canSubmit
    }

    var isEmpty: Bool {
        items.isEmpty
    }

    var isNaming: Bool {
        state.presented.step == .name
    }

    var canShowAmount: Bool {
        !state.fields.draft.trimmedName.isEmpty
    }

    var canFinish: Bool {
        state.fields.draft.editing == nil && !canShowAmount
    }

    var stepTitle: String {
        canFinish ? "完了" : "次へ"
    }

    var liveQuantityText: String {
        let draft = state.fields.draft
        let unit = draft.unit.amount > 0 ? Yen.text(draft.unit.amount) : "¥—"
        return "\(draft.quantityValue) × \(unit)"
    }

    var submitTitle: String {
        state.fields.draft.editing == nil ? "追加" : "変更"
    }

    func isReduced(_ item: EntryItem.Draft) -> Bool {
        marksReduced && item.taxRate == .reduced
    }

    func isAdded(_ index: Int) -> Bool {
        state.notices.added.isShowing(index)
    }

    func isPeeking(_ index: Int) -> Bool {
        state.notices.swipeHint.isShowing(index)
    }
}

private extension EntryItemModel.Output {
    var items: [EntryItem.Draft] {
        entry.state.items.list
    }

    var liveItems: [EntryItem.Draft] {
        let draft = state.fields.draft

        guard draft.canSubmit else {
            return items
        }

        guard let index = draft.editing?.index else {
            return items + [draft.lineItem]
        }

        var list = items

        if list.indices.contains(index) {
            list[index] = draft.lineItem
        }

        return list
    }

    var editedItem: EntryItem.Draft? {
        guard
            let index = state.fields.draft.editing?.index,
            items.indices.contains(index)
        else {
            return nil
        }

        return items[index]
    }
}

public extension EntryItemModel.Line {
    var id: String {
        switch self {
        case let .item(index, _): Self.id(of: .row(index))
        case let .cancelled(removed): "cancelled-\(removed.id)"
        case .live: Self.id(of: .live)
        }
    }

    static func id(of target: EntryItemModel.ScrollTarget) -> String {
        switch target {
        case let .row(index): "item-\(index)"
        case .live: "live"
        }
    }
}
