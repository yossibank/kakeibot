import Core
import Foundation
import Observation
import Store

public extension StampEditModel {
    @MainActor
    @Observable
    final class Input: EditHidingInput {
        public internal(set) var baseline: IconDraft?
        public internal(set) var isHidden = false

        public let editingId: ShelfIcon.ID?

        init(
            editingId: ShelfIcon.ID?,
            baseline: IconDraft
        ) {
            self.editingId = editingId
            self.baseline = baseline
        }
    }
}
