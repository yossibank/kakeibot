import Core
import CoreGraphics
import Observation

public extension EntryReceiptFlow {
    enum Step: Hashable, Sendable {
        case guide
        case camera
        case reading
    }

    enum Outcome: Equatable {
        case unread
        case read(itemCount: Int, hasAmount: Bool)
    }

    struct Fields: ScreenEditable {
        public var hidesGuide = false
    }

    struct Presented: ScreenEditable {
        public var offer = Shown<String>()

        public internal(set) var step: Step?
    }

    @MainActor
    @Observable
    final class State {
        public var fields = Fields()
        public var presented = Presented()

        public internal(set) var outcome = ScreenOutcome<Outcome>()
    }
}
