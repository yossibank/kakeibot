import Core
import Observation
import Store

public extension ThemeStyleModel {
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

public extension ThemeStyleModel.Output {
    var style: ThemeStyle {
        state.presented.preview ?? input.style
    }

    var savedStyle: ThemeStyle {
        input.style
    }
}
