import Core
import FeatureModels
import Observation

extension WhatsNewModel {
    @MainActor
    @Observable
    final class Input {
        let seenVersion: String?

        init(seenVersion: String?) {
            self.seenVersion = seenVersion
        }
    }
}
