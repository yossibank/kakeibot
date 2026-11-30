import Core
import Observation

public extension MainModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var today: LocalDate
        public internal(set) var launchScreen: LaunchScreen?

        init(today: LocalDate) {
            self.today = today
        }
    }
}
