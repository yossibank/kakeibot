import Core
import Foundation
import Observation
import Store

public extension TemplateEditModel {
    @MainActor
    @Observable
    final class Input: EditHidingInput {
        public internal(set) var options: EntryOptions?
        public internal(set) var cardBills: [Recurring] = []
        public internal(set) var baseline: EntryTemplateDraft?
        public internal(set) var isHidden = false
        public internal(set) var type: Entry.Kind

        public let editingId: EntryTemplate.ID?

        init(
            type: Entry.Kind,
            editingId: EntryTemplate.ID?
        ) {
            self.type = type
            self.editingId = editingId
        }
    }
}
