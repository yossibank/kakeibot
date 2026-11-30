import Core
import FeatureModels
import Observation

extension WhatsNewModel {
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

extension WhatsNewModel.Output {
    var release: WhatsNewRelease? {
        let releases = WhatsNewRelease.all
        return releases.first { $0.version == state.fields.version } ?? releases.first
    }

    func isNew(_ release: WhatsNewRelease) -> Bool {
        AppVersion.isNewer(release.version, than: input.seenVersion)
    }
}
