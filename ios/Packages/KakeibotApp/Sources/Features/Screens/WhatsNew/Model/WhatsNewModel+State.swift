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

extension WhatsNewModel.State {
    func choose(_ version: String) {
        guard version != fields.version else {
            return
        }

        fields.version = version
    }
}
