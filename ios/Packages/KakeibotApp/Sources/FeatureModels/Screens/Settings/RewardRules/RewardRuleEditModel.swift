import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class RewardRuleEditModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output
    public let flow: EditFlow<Void>

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        editing id: RewardRule.ID? = nil
    ) {
        let state = State(wait: parts.wait)
        let output = Output(state: state)
        let input = Input(editingId: id, baseline: output.draft)
        let source = Source(state: state, input: input, output: output, parts: parts)

        self.state = state
        self.input = input
        self.output = output
        self.flow = EditFlow(source: source)
        self.dependencies = parts
    }
}

extension RewardRuleEditModel {
    @MainActor
    struct Source {
        let state: State
        let input: Input
        let output: Output
        let dependencies: ScreenParts

        init(
            state: State,
            input: Input,
            output: Output,
            parts: ScreenParts
        ) {
            self.state = state
            self.input = input
            self.output = output
            self.dependencies = parts
        }
    }
}

public extension RewardRuleEditModel {
    func load() async {
        guard let editingId = input.editingId else {
            return
        }

        do {
            let list = try await dependencies.database.rewardRuleList()
            let rule = list.rules.first { $0.id == editingId }

            guard
                let rule,
                let saved = list.icons[rule.iconId]
            else {
                state.notices.error.show(Self.loadFailedMessage)
                return
            }

            apply(rule, icon: saved)
            input.hasLogs = list.total(of: rule) != nil
            input.isHidden = !rule.isActive
            input.baseline = output.draft
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    @discardableResult
    func save() async -> Void? {
        await source.store()
    }

    func press(_ key: AmountCalculator.Key) {
        state.submodels.calculator.press(key)
    }
}

extension RewardRuleEditModel {
    var source: Source {
        Source(state: state, input: input, output: output, parts: dependencies)
    }

    func apply(
        _ rule: RewardRule,
        icon saved: Icon
    ) {
        state.fields.name = rule.name
        state.submodels.calculator = AmountCalculator(amount: rule.amount)
        state.submodels.icon.apply(saved)
    }
}

private extension RewardRuleEditModel {
    static let loadFailedMessage = "決まりを読めませんでした"
}

extension RewardRuleEditModel.Source: EditFlowSource {
    var isEditing: Bool {
        input.editingId != nil
    }

    var isChanged: Bool {
        input.baseline.map { $0 != output.draft } ?? false
    }

    var problem: String? {
        output.draft.problems.first?.message
    }

    var isHidden: Bool {
        input.isHidden
    }

    func store() async -> Void? {
        do {
            try await dependencies.database.save(
                output.draft,
                editing: input.editingId,
                at: dependencies.clock.now
            )

            return ()
        } catch {
            state.notices.error.show(SettingsEditMessage.saveFailed, for: error)
            return nil
        }
    }

    func storeHidden(_ isHidden: Bool) async throws {
        guard let editingId = input.editingId else {
            return
        }

        try await dependencies.database.setHidden(
            editingId,
            isHidden: isHidden,
            at: dependencies.clock.now
        )

        input.isHidden = isHidden
    }

    func remove() async throws -> Deletion? {
        guard let editingId = input.editingId else {
            return nil
        }

        return try await dependencies.database.deleteRewardRule(editingId)
    }
}
