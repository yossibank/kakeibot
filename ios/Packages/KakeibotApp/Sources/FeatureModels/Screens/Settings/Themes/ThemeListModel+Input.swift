import Core
import Observation
import Store

public extension ThemeListModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var current: ThemeChoice = .system
        public internal(set) var customThemes: [Theme] = []

        public let hint = SettingsFoldInput.hint(.themes)
    }
}
