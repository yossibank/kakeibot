import Core
import FeatureModels
import Observation

extension WhatsNewModel {
    struct Fields: ScreenEditable {
        var version: String
    }

    @MainActor
    @Observable
    final class State {
        var fields: Fields

        init(version: String) {
            self.fields = Fields(version: version)
        }
    }
}
