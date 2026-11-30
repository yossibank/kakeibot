import Foundation
import Observation
import OSLog

public extension ProPurchaseModel {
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

public extension ProPurchaseModel.Output {
    var isWorking: Bool {
        state.task.isRunning
    }

    var purchaseTitle: String {
        guard let price = input.price else {
            return "購入する"
        }

        return "\(price) で購入する"
    }
}
