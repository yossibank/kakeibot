import Core
import Foundation
import Observation
import Store

public extension AssetsRewardGoalEditModel {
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

public extension AssetsRewardGoalEditModel.Output {
    var draft: RewardGoalDraft {
        RewardGoalDraft(name: state.fields.name, targetAmount: state.submodels.calculator.amount)
    }

    var remaining: Int {
        max(state.submodels.calculator.amount - input.balance, 0)
    }

    var progress: Double {
        guard state.submodels.calculator.amount > 0 else {
            return 0
        }

        return Double(input.balance) / Double(state.submodels.calculator.amount)
    }
}
