import Observation

public extension ProOfferModel {
    enum Destination: Hashable, Sendable {
        case pro
    }

    struct Presented: ScreenEditable {
        public var destination = Shown<Destination>()
    }

    @MainActor
    @Observable
    final class State {
        public var presented = Presented()
    }
}
