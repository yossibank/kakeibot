import Core
import Observation

public extension SupportModel {
    @MainActor
    @Observable
    final class State {
        public var fields = Fields()
        public var presented = Presented()

        public internal(set) var outcome = ScreenOutcome<ContactMessage>()

        public let notices: Notices
        public let task = ModelTask()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }

    struct Fields: ScreenEditable {
        public internal(set) var topic: SupportTopic?
        public internal(set) var since: SupportSince?

        public var text = ""
        public var email = ""
    }

    struct Presented: ScreenEditable {
        public var prompt = Shown<Prompt>()
    }

    enum Prompt: Hashable, Sendable {
        case discard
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
    final class Input {
        public let device: ContactDevice

        init(device: ContactDevice) {
            self.device = device
        }
    }
}
