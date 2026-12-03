import Core
import Observation

public extension WhatsNewModel {
    @MainActor
    final class Output {
        let input: Input
        let state: State

        init(
            input: Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension WhatsNewModel.Output {
    var version: String? {
        let versions = input.versions
        return versions.first { $0 == state.fields.version } ?? versions.first
    }

    func isNew(_ version: String) -> Bool {
        AppVersion.isNewer(version, than: input.seenVersion)
    }
}
