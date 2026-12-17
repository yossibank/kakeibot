import Core

public extension RecordsModel {
    func markFresh(_ change: EntryChange) {
        guard change.kind == .recorded else {
            return
        }

        state.presented.freshIds.insert(change.entry.id)

        if let fee = change.fee {
            state.presented.freshIds.insert(fee.id)
        }
    }

    func clearFresh() {
        guard !state.presented.freshIds.isEmpty else {
            return
        }

        state.presented.freshIds.removeAll()
    }
}
