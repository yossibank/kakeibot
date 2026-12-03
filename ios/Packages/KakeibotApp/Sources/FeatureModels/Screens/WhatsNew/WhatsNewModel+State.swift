import Core
import Observation

public extension WhatsNewModel {
    struct Fields: ScreenEditable {
        public internal(set) var version: String
    }

    @MainActor
    @Observable
    final class State {
        public var fields: Fields

        init(version: String) {
            self.fields = Fields(version: version)
        }
    }
}
