import Core
import Observation
import Store

public extension ThemeStyleModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var style: ThemeStyle = .standard
        public internal(set) var openedStyle: ThemeStyle?

        public let textHint = SettingsFoldInput.hint(.themeText)
        public let lookHint = SettingsFoldInput.hint(.themeLook)
    }
}
