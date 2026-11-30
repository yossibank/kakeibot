import Core
import Foundation
import Observation

public extension EntryVoiceFlow {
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

public extension EntryVoiceFlow.Output {
    var isActive: Bool {
        state.presented.step != nil
    }
}
