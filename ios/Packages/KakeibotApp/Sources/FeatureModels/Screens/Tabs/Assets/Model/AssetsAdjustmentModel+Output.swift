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

    var canSave: Bool {
        difference != 0
    }

    var differenceText: String {
        canSave ? Yen.text(difference, type: .income) : "なし"
    }

    var differenceNote: String {
        canSave ? "差は今日の記録に入ります" : "記録の残高と同じです"
    }

    var saveTitle: String {
        canSave ? "\(differenceText) で合わせる" : "合わせる"
    }
}
