import Observation

public extension AppReviewModel {
    @MainActor
    @Observable
    final class State {
        public internal(set) var outcome = ScreenOutcome<Void>()
    }
}
