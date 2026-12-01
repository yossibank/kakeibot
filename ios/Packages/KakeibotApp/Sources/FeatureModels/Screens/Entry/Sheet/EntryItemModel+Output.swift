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

        var lines: [EntryItemModel.Line] = items.enumerated().map { index, item in
            isInputting && draft.isEditing(index)
                ? .live
                : .item(index: index, item: item)
        }

        if let cancelled = state.presented.cancelled {
            lines.insert(.cancelled(cancelled), at: min(cancelled.index, lines.count))
        }

        if isInputting, draft.editing == nil {
            lines.append(.live)
        }

        return lines
    }

    var liveSubtotal: Int {
        let draft = state.fields.draft
        let subtotal = entry.itemTotals.subtotal

        if let edited = editedItem {
            return subtotal - edited.amount + draft.lineAmount
        }

        return subtotal + (draft.canSubmit ? draft.lineAmount : 0)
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

    var taxTitle: String {
        switch state.fields.draft.taxRate {
        case nil: "税込"
        case .reduced: "税 8%"
        case .standard: "税 10%"
        }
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

private extension EntryItemModel.Output {
    var items: [EntryItem.Draft] {
        entry.state.items.list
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
