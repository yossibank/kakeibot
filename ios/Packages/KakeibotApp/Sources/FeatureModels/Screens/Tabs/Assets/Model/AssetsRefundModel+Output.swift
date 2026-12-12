import Core
import Observation

public extension AssetsRefundModel {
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

public extension AssetsRefundModel.Output {
    var amount: Int {
        input.row.refund?.amount ?? 0
    }

    var problem: String? {
        guard state.fields.walletId != nil else {
            return "入れる口座がありません"
        }

        return state.fields.date > input.today ? "今日までの日を選んでください" : nil
    }
}
