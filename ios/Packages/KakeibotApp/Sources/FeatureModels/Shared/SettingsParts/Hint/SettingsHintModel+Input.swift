import Core
import Observation
import Store

public extension SettingsHintModel {
    @MainActor
    @Observable
    final class Input {
        public let hint: SettingsFoldInput

        init(screen: SettingsScreen) {
            self.hint = .hint(screen)
        }
    }
}
