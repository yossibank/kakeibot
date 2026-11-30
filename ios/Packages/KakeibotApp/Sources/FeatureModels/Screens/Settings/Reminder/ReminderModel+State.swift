import Core
import Foundation
import Observation
import Store

public extension ReminderModel {
    enum Picker: Hashable, Sendable {
        case timePicker
    }

    struct Presented: ScreenEditable {
        public var picker: Shown<Picker>

        public internal(set) var previewDay: Weekday
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var presented: Presented

        public let notices: Notices

        init(
            presented: Presented,
            wait: ScreenWait
        ) {
            self.notices = Notices(wait: wait)
            self.presented = presented
        }
    }
}
