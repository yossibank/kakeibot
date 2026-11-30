import Core
import Foundation
import Observation
import Store

public extension CategoryListModel {
    enum Destination: Hashable, Sendable {
        case new(EntryCategory.Kind)
        case edit(EntryCategory.Kind, EntryCategory.ID)
    }

    struct Fields: SettingsBoardFields {
        public var kind: EntryCategory.Kind
        public var movingOrder: [EntryCategory.ID]?
    }

    typealias Presented = SettingsBoardShown<EntryCategory.ID, Destination>

    typealias Notices = SettingsBoardNotices<EntryCategory.ID>

    @MainActor
    @Observable
    final class State: SettingsBoardState {
        public var fields: Fields
        public var presented = Presented()

        public let notices: Notices

        init(
            kind: EntryCategory.Kind,
            wait: ScreenWait
        ) {
            self.notices = SettingsBoardNotices(wait: wait)
            self.fields = Fields(kind: kind)
        }
    }
}
