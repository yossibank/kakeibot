import Core
import Observation

@MainActor
@Observable
public final class EntryItemModel {
    public let state: State
    public let output: Output

    let wait: ScreenWait

    init(
        entry: EntryModel.Output,
        isSlipOpen: Bool,
        wait: ScreenWait
    ) {
        let state = State(
            isSlipOpen: isSlipOpen,
            rowCount: entry.state.receipt.list.count,
            wait: wait
        )

        self.state = state
        self.output = Output(state: state, entry: entry)
        self.wait = wait
    }
}

public extension EntryItemModel {
    nonisolated static var addedDuration: Duration {
        .seconds(3)
    }

    nonisolated static var swipeHintDelay: Duration {
        .milliseconds(600)
    }

    nonisolated static var swipeHintDuration: Duration {
        .milliseconds(900)
    }

    func reset(for entry: EntryModel) {
        state.fields.draft = Draft(taxRate: entry.state.receipt.list.last?.taxRate)
        state.presented.step = .name
    }

    func startAdding(in entry: EntryModel) {
        state.presented.row.closeAll()
        reset(for: entry)
        state.presented.isSlipOpen = true
    }

    func edit(
        _ index: Int,
        in entry: EntryModel
    ) {
        guard entry.state.receipt.hasItem(at: index) else {
            return
        }

        state.presented.row.closeAll()
        state.fields.draft = Draft(editing: entry.state.receipt.list[index], at: index)
        state.presented.step = .amount
        state.presented.isSlipOpen = true
    }

    func callKeyboard() {
        state.presented.keyboardRound += 1
    }

    func noteKeyboardClosed() {
        state.presented.closedRound += 1
    }

    func submitName() {
        state.presented.isNameSubmitted = true
        showAmount()
    }

    func takeNameSubmission() -> Bool {
        let isSubmitted = state.presented.isNameSubmitted
        state.presented.isNameSubmitted = false
        return isSubmitted
    }

    func showAmount() {
        let draft = state.fields.draft

        guard !draft.trimmedName.isEmpty else {
            return
        }

        state.presented.isNameSubmitted = false

        if draft.followsSavedTaxRate {
            let rate = output.entry.items.taxRate(
                for: draft.trimmedName,
                otherwise: draft.startingTaxRate
            )

            state.fields.draft.followTaxRate(rate)
        }

        state.presented.step = .amount
    }

    func showName() {
        state.presented.step = .name
    }

    func finish(in entry: EntryModel) -> Bool {
        guard !output.hasUnfinishedDraft else {
            state.presented.overlay.show(.discard)
            return false
        }

        keepReadyDraft(in: entry)

        return true
    }

    func keepReadyDraft(in entry: EntryModel) {
        if state.presented.isSlipOpen, state.fields.draft.canSubmit {
            submit(in: entry)
        }
    }

    func toggleBreakdown() {
        state.presented.isBreakdownOpen.toggle()
    }

    func close() {
        state.presented.isSlipOpen = false
        state.presented.step = .name
    }

    func submit(in entry: EntryModel) {
        guard state.fields.draft.canSubmit else {
            return
        }

        if state.fields.draft.editing != nil {
            update(in: entry)
        } else {
            followRows(of: entry)
            add(to: entry)
            insertRowKey(at: entry.state.receipt.list.count - 1)
            state.notices.added.show(entry.state.receipt.list.count - 1)
            reset(for: entry)
            state.outcome.send(.live)
        }
    }

    func add(to entry: EntryModel) {
        let draft = state.fields.draft

        entry.addItem(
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

        entry.updateItem(
            at: editing.index,
            name: draft.trimmedName,
            quantity: draft.lineQuantity,
            amount: draft.lineAmount,
            taxRate: draft.taxRate
        )
    }

    func strike(
        _ index: Int,
        in entry: EntryModel
    ) {
        guard state.presented.struckRow == nil, entry.state.receipt.hasItem(at: index) else {
            return
        }

        state.presented.row.closeAll()
        state.presented.struckRow = index
    }

    func remove(
        _ index: Int,
        from entry: EntryModel
    ) {
        state.presented.struckRow = nil
        followRows(of: entry)

        guard let removed = entry.removeItem(at: index) else {
            return
        }

        state.presented.rowKeys.remove(at: index)
        state.presented.row.closeAll()
        state.notices.added.clear()

        if state.fields.draft.isEditing(index) {
            reset(for: entry)
            close()
        } else {
            state.fields.draft.shiftEditing(afterRemoving: index)
        }

        state.presented.cancelled.append(removed)
    }

    func restoreLast(in entry: EntryModel) {
        guard
            state.presented.struckRow == nil,
            let removed = state.presented.cancelled.popLast()
        else {
            return
        }

        followRows(of: entry)

        let index = min(removed.index, entry.state.receipt.list.count)

        entry.restoreItem(removed)
        insertRowKey(at: index)
        state.presented.row.closeAll()
        state.fields.draft.shiftEditing(afterRestoring: index)
        state.notices.added.show(index)
        state.outcome.send(.row(index))
    }

    func scroll(
        to index: Int,
        in entry: EntryModel
    ) {
        guard entry.state.receipt.hasItem(at: index) else {
            return
        }

        state.outcome.send(.row(index))
    }

    func scrollToLive() {
        guard state.presented.isSlipOpen else {
            return
        }

        state.outcome.send(.live)
    }

    func showSwipeHint(in entry: EntryModel) async {
        guard entry.output.items.showsSwipeHint, !state.presented.isSlipOpen else {
            return
        }

        var isShown = false

        await wait.after(Self.swipeHintDelay) { [weak self] in
            guard let self, !state.presented.isSlipOpen else {
                return
            }

            state.notices.swipeHint.show(0)
            isShown = true
        }
        .value

        guard isShown else {
            return
        }

        await entry.state.submodels.items.markSwipeShown()
    }

    func press(_ key: AmountCalculator.Key) {
        state.fields.draft.press(key)
    }

    func select(_ target: Target) {
        state.fields.draft.target = target
    }

    func toggleDiscount() {
        state.fields.draft.toggleDiscount()
    }

    func setTaxRate(_ rate: EntryItem.TaxRate?) {
        state.fields.draft.chooseTaxRate(rate)
    }

    func changeQuantity(by step: Int) {
        state.fields.draft.setQuantity(state.fields.draft.quantityValue + step)
    }

    func choose(_ suggestion: String) {
        state.fields.draft.name = suggestion
        showAmount()
    }
}

private extension EntryItemModel {
    func followRows(of entry: EntryModel) {
        let count = entry.state.receipt.list.count

        guard state.presented.rowKeys.count != count else {
            return
        }

        let first = state.presented.nextRowKey

        state.presented.rowKeys = Array(first..<first + count)
        state.presented.nextRowKey = first + count
    }

    func insertRowKey(at index: Int) {
        state.presented.rowKeys.insert(state.presented.nextRowKey, at: index)
        state.presented.nextRowKey += 1
    }
}
