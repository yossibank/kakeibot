import Core
import Foundation
import Observation
import Store

public extension EntryNoticeModel {
    @MainActor
    final class Output {
        let state: State

        init(state: State) {
            self.state = state
        }
    }
}

public extension EntryNoticeModel.Output {
    var change: EntryChange? {
        if case let .changed(change) = state.notice {
            change
        } else {
            nil
        }
    }
}
