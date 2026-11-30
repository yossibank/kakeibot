import Observation

public extension AppIconListModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var current: AppIconChoice

        init(current: AppIconChoice) {
            self.current = current
        }
    }
}
