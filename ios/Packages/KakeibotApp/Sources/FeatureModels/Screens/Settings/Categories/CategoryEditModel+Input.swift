import Core
import Foundation
import Observation
import Store

public extension CategoryEditModel {
    @MainActor
    @Observable
    final class Input: EditHidingInput {
        public internal(set) var hasEntries = false
        public internal(set) var baseline: Snapshot?
        public internal(set) var isHidden = false

        public let kind: EntryCategory.Kind
        public let editingId: EntryCategory.ID?

        init(
            kind: EntryCategory.Kind,
            editingId: EntryCategory.ID?
        ) {
            self.kind = kind
            self.editingId = editingId
        }
    }
}
