import Core
import Foundation
import Observation
import Store

public extension RewardRuleEditModel {
    @MainActor
    final class Output {
        let state: State

        init(state: State) {
            self.state = state
        }
    }
}

public extension RewardRuleEditModel.Output {
    var amount: Int? {
        state.submodels.calculator.amount > 0 ? state.submodels.calculator.amount : nil
    }

    var draft: RewardRuleDraft {
        RewardRuleDraft(
            name: state.fields.name,
            amount: state.submodels.calculator.amount,
            icon: state.submodels.icon.draft
        )
    }
}
