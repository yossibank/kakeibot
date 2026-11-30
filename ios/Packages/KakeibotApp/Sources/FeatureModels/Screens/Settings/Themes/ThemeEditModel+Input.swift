import Core
import Foundation
import Observation
import Store

public extension ThemeEditModel {
    @MainActor
    @Observable
    final class Input {
        public let editingId: Theme.ID?
        public let baseline: ThemeDraft

        init(
            editingId: Theme.ID?,
            baseline: ThemeDraft
        ) {
            self.editingId = editingId
            self.baseline = baseline
        }
    }
}
