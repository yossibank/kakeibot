import Core
import Foundation
import Observation
import Store

public extension RecurringListModel {
    enum Destination: Hashable, Sendable {
        case new(Entry.Kind)
        case edit(Entry.Kind, Recurring.ID)
    }

    struct Fields: SettingsBoardFields {
        public var type: Entry.Kind = .expense
        public var movingOrder: [Recurring.ID]?
    }

    typealias Presented = SettingsBoardShown<Recurring.ID, Destination>

    typealias Notices = SettingsBoardNotices<Recurring.ID>

    @MainActor
    @Observable
    final class State: SettingsBoardState {
        public var fields = RecurringListModel.Fields()
        public var presented = Presented()

        public let notices: Notices

        init(wait: ScreenWait) {
            self.notices = SettingsBoardNotices(wait: wait)
        }
    }
}
