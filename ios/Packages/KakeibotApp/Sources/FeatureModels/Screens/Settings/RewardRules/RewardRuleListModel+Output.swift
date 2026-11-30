import Core
import Foundation
import Observation
import Store

public extension RewardRuleListModel {
    @MainActor
    final class Output: SettingsBoardOutput {
        public let state: SettingsBoardMovingState<RewardRule.ID>

        let input: SettingsBoardSnapshotInput<RewardRuleList>

        init(
            input: SettingsBoardSnapshotInput<RewardRuleList>,
            state: SettingsBoardMovingState<RewardRule.ID>
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension RewardRuleListModel.Output {
    var items: [RewardRule] {
        input.snapshot?.rules ?? []
    }

    func icon(for rule: RewardRule) -> Icon? {
        input.snapshot?.icons[rule.iconId]
    }

    func total(for rule: RewardRule) -> RewardRuleList.Total? {
        input.snapshot?.total(of: rule)
    }

    func isHidden(_ item: RewardRule) -> Bool {
        !item.isActive
    }
}
