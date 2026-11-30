import Core
import FeatureModels
import Observation

@MainActor
@Observable
final class WhatsNewModel {
    let state: State
    let input: Input
    let output: Output

    init(
        seenVersion: String?,
        version: String
    ) {
        let state = State(version: version)
        let input = Input(seenVersion: seenVersion)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
    }
}

extension WhatsNewModel {
    func choose(_ version: String) {
        state.choose(version)
    }
}
