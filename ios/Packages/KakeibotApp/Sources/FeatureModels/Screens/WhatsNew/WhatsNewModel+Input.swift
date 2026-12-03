import Core
import Observation

public extension WhatsNewModel {
    @MainActor
    @Observable
    final class Input {
        public let seenVersion: String?
        public let versions: [String]

        init(
            seenVersion: String?,
            versions: [String]
        ) {
            self.seenVersion = seenVersion
            self.versions = versions
        }
    }
}
