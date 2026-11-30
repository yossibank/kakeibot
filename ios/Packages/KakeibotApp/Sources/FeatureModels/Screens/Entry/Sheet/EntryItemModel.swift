import Core
import Observation

@MainActor
@Observable
public final class EntryItemModel {
    public let state: State

    init(
        isSlipOpen: Bool,
        wait: ScreenWait
    ) {
        self.state = State(isSlipOpen: isSlipOpen, wait: wait)
    }
}

public extension EntryItemModel {
    func reset(for entry: EntryModel) {
        state.fields.draft = Draft(taxRate: entry.state.items.list.last?.taxRate)
    }

    func edit(
        _ index: Int,
        in entry: EntryModel
    ) {
        guard entry.state.items.hasItem(at: index) else {
            return
        }

        state.fields.draft = Draft(editing: entry.state.items.list[index], at: index)
    }

    func add(to entry: EntryModel) {
        let draft = state.fields.draft

        entry.state.addItem(
            name: draft.trimmedName,
            quantity: draft.quantityValue,
            amount: draft.lineAmount,
            taxRate: draft.taxRate
        )
    }

    func update(in entry: EntryModel) {
        let draft = state.fields.draft

        guard let editing = draft.editing else {
            return
        }

        entry.state.updateItem(
            at: editing.index,
            name: draft.trimmedName,
            quantity: draft.lineQuantity,
            amount: draft.lineAmount,
            taxRate: draft.taxRate
        )
    }

    func remove(
        _ index: Int,
        from entry: EntryModel
    ) {
        if let removed = entry.state.removeItem(at: index) {
            state.notices.removed.show(removed)
        }
    }

    func restore(
        _ removed: EntryModel.RemovedItem,
        in entry: EntryModel
    ) {
        state.fields.draft.shiftEditing(afterRestoring: removed.index)
        entry.state.restoreItem(removed)
    }

    func scroll(
        to index: Int,
        in entry: EntryModel
    ) {
        guard entry.state.items.hasItem(at: index) else {
            return
        }

        state.outcome.send(index)
    }
}
