import Core
import Observation

@MainActor
@Observable
public final class WhatsNewModel {
    public let state: State
    public let input: Input
    public let output: Output

    public init(
        seenVersion: String?,
        version: String,
        versions: [String]
    ) {
        let state = State(version: version)
        let input = Input(seenVersion: seenVersion, versions: versions)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
    }
}

public extension WhatsNewModel {
    func choose(_ version: String) {
        guard version != state.fields.version else {
            return
        }

        state.fields.version = version
    }
}
