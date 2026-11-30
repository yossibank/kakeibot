import Core
import Observation
import Store

public extension SettingsMenuValueModel {
    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    struct Choice: Equatable, Sendable {
        public private(set) var pending: Value?

        public init() {}
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public let notices: Notices

        public internal(set) var choice = Choice()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

public extension SettingsMenuValueModel.Choice {
    func value(over saved: Value) -> Value {
        pending ?? saved
    }

    mutating func begin(_ value: Value) {
        pending = value
    }

    mutating func end(_ value: Value) {
        if pending == value {
            pending = nil
        }
    }

    mutating func clear() {
        pending = nil
    }
}
