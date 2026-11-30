import Core
import Foundation
import Store

public extension RecordsModel {
    func rewardRuleEditModel() -> RewardRuleEditModel {
        RewardRuleEditModel(parts: dependencies)
    }

    func toggleReward(
        _ rule: RewardRule,
        on date: LocalDate
    ) async {
        guard output.canReward(on: date) else {
            return
        }

        let isAchieved = !output.isAchieved(rule, on: date)

        guard rule.isActive || !isAchieved else {
            return
        }

        do {
            try await dependencies.database.setReward(
                rule.id,
                isAchieved: isAchieved,
                on: date,
                at: dependencies.clock.now
            )
        } catch AppDatabase.RewardRuleWriteError.shortOfBalance {
            state.notices.error.show(Self.rewardShortOfBalanceMessage)
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
        }
    }
}

private extension RecordsModel {
    static let rewardShortOfBalanceMessage = "貯金箱の残高が足りないため、達成を外せません"
}

public extension RecordsModel.Output {
    var rewardRules: [RewardRule] {
        input.rewardBank?.activeRules ?? []
    }

    func rewardRules(on date: LocalDate) -> [RewardRule] {
        input.rewardBank?.rules(on: date) ?? []
    }

    func rewardIcon(for rule: RewardRule) -> Icon? {
        input.rewardBank?.icon(for: rule)
    }

    func rewardTotal(on date: LocalDate) -> Int {
        input.rewardBank?.total(on: date) ?? 0
    }

    func isAchieved(
        _ rule: RewardRule,
        on date: LocalDate
    ) -> Bool {
        let logs = input.rewardBank?.logs(on: date) ?? []
        return logs.contains { $0.ruleId == rule.id }
    }

    func canReward(on date: LocalDate) -> Bool {
        date <= input.today
    }
}
