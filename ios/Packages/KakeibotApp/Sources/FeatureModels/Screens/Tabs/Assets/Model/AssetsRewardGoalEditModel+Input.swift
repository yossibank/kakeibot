import Core
import Foundation
import Observation
import Store

public extension AssetsRewardGoalEditModel {
    @MainActor
    @Observable
    final class Input {
        public let editingId: RewardGoal.ID?
        public let baseline: RewardGoalDraft

        let balance: Int

        init(
            editingId: RewardGoal.ID?,
            baseline: RewardGoalDraft,
            balance: Int
        ) {
            self.editingId = editingId
            self.baseline = baseline
            self.balance = balance
        }
    }
}
