import Core
import Foundation
import Observation
import Store

public extension TemplateListModel {
    @MainActor
    @Observable
    final class Input: SettingsBoardInput {
        public internal(set) var snapshot: [EntryTemplate]?
        public internal(set) var list: EntryList?

        public let hint = SettingsFoldInput.hint(.templates)
        public let hiddenList = SettingsFoldInput.hiddenList(.templates)
    }
}
