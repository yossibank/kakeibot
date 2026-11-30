import Core
import Foundation
import Observation
import Store

public extension SettingsMenuResetModel {
    enum Prompt: Hashable, Sendable {
        case deleteAll
    }

    struct Presented: ScreenEditable {
        public var prompt = Shown<Prompt>()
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
        public var presented = Presented()

        public let notices: Notices
        public let task = ModelTask()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}
