import Core
import Observation
import Store

public extension LaunchScreenModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var screen: LaunchScreen = .home

        public let hint = SettingsFoldInput.hint(.launchScreen)
    }
}
