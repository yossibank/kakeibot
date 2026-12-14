import Core
import Foundation
import Observation
import Store

public extension RewardRuleEditModel {
    @MainActor
    @Observable
    final class Input: EditHidingInput {
        public internal(set) var hasLogs = false
        public internal(set) var baseline: RewardRuleDraft?
        public internal(set) var isHidden = false

        public let editingId: RewardRule.ID?

        init(
            editingId: RewardRule.ID?,
            baseline: RewardRuleDraft
        ) {
            self.editingId = editingId
            self.baseline = baseline
        }
    }
}
