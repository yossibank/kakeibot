import Core
import CoreGraphics
import Observation

public extension EntryReceiptFlow {
    @MainActor
    final class Output {
        let state: State

        init(state: State) {
            self.state = state
        }
    }
}

public extension EntryReceiptFlow.Output {
    var isScanning: Bool {
        state.presented.step == .camera
    }
}
