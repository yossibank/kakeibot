import Core
import Observation
import Store

public extension SetupModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var progress: SetupProgress?
        public internal(set) var isEntryOpened = true
        public internal(set) var launchScreen: LaunchScreen = .home
        public internal(set) var theme: ThemeChoice = .system
        public internal(set) var customThemes: [Theme] = []

        var cardClosed: Bool?
        var seenNews: Loadable<String?> = .loading

        let newsVersion: String

        init(newsVersion: String) {
            self.newsVersion = newsVersion
        }
    }
}
