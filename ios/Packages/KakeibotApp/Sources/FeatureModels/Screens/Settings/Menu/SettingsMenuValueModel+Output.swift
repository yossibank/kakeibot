import Core
import Observation
import Store

public extension SettingsMenuValueModel {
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

public extension SettingsMenuValueModel.Output {
    var value: Value {
        state.choice.value(over: input.value)
    }
}
