import Core
import Foundation
import Observation
import Store

public extension TemplateListModel {
    enum Destination: Hashable, Sendable {
        case new(Entry.Kind)
        case edit(Entry.Kind, EntryTemplate.ID)
    }

    struct Fields: SettingsBoardFields {
        public var type: Entry.Kind = .expense
        public var movingOrder: [EntryTemplate.ID]?
    }

    typealias Presented = SettingsBoardShown<EntryTemplate.ID, Destination>
    typealias Notices = SettingsBoardNotices<EntryTemplate.ID>

    @MainActor
    @Observable
    final class State: SettingsBoardState {
        public var fields = TemplateListModel.Fields()
        public var presented = Presented()

        public let notices: Notices

        init(
            type: Entry.Kind,
            wait: ScreenWait
        ) {
            self.notices = SettingsBoardNotices(wait: wait)
            self.fields = TemplateListModel.Fields(type: type)
        }
    }
}
