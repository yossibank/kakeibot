import Core
import Foundation
import Observation
import Store

public extension AssetsAdjustmentModel {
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

public extension AssetsAdjustmentModel.Output {
    var difference: Int {
        state.submodels.calculator.amount - input.balance
    }

    var isTyped: Bool {
        !state.submodels.calculator.tokens.isEmpty
    }

    var isSame: Bool {
        isTyped && difference == 0
    }

    var canSave: Bool {
        isTyped && difference != 0
    }

    var problem: String? {
        if !isTyped {
            return "実際の残高を入れてください"
        }

        return isSame ? "記録の残高と同じです" : nil
    }

    var differenceText: String {
        Yen.text(difference, type: .income)
    }

    var saveTitle: String {
        canSave ? "\(differenceText) で合わせる" : "合わせる"
    }
}
