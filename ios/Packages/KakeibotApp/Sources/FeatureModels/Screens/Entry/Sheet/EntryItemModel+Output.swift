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
        case item(index: Int, key: Int, item: EntryItem.Draft)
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
                : .item(index: index, key: rowKey(at: index), item: item)
        }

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
        let pieces = EntryModel.pieceCount(amount: draft.lineAmount, quantity: draft.lineQuantity)

        if let edited = editedItem {
            let before = EntryModel.pieceCount(amount: edited.amount, quantity: edited.quantity)
            return count - before + pieces
        }

        return count + (draft.canSubmit ? pieces : 0)
    }

    var cancelledCount: Int {
        state.presented.cancelled.count
    }

    var canRestore: Bool {
        !state.presented.cancelled.isEmpty
    }

    var isStriking: Bool {
        state.presented.struckRow != nil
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

    var hasUnfinishedDraft: Bool {
        let draft = state.fields.draft

        guard isInputting, !draft.canSubmit else {
            return false
        }

        return !draft.trimmedName.isEmpty || draft.unit.amount > 0
    }

    var showsBreakdown: Bool {
        !isInputting && (state.presented.isBreakdownOpen || entry.hasItemAdjustment)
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

        guard draft.unit.amount > 0 else {
            return "× \(draft.quantityValue)"
        }

        return "\(draft.quantityValue) × \(Yen.text(draft.unit.amount))"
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

    func isStruck(_ index: Int) -> Bool {
        state.presented.struckRow == index
    }

    func isPeeking(_ index: Int) -> Bool {
        state.notices.swipeHint.isShowing(index)
    }

    func lineId(of target: EntryItemModel.ScrollTarget) -> String {
        switch target {
        case let .row(index): EntryItemModel.Line.rowId(rowKey(at: index))
        case .live: EntryItemModel.Line.liveId
        }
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

    func rowKey(at index: Int) -> Int {
        let keys = state.presented.rowKeys

        guard keys.count == items.count, keys.indices.contains(index) else {
            return -index - 1
        }

        return keys[index]
    }
}

public extension EntryItemModel.Line {
    static let liveId = "live"

    var id: String {
        switch self {
        case let .item(_, key, _): Self.rowId(key)
        case .live: Self.liveId
        }
    }

    static func rowId(_ key: Int) -> String {
        "item-\(key)"
    }
}
