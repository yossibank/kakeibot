import Core
import Observation
import Store

public extension SettingsMenuValueModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var value: Value

        init(value: Value) {
            self.value = value
        }
    }
}
