import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class AssetsRewardGoalEditModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output
    public let flow: EditFlow<Void>

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        editing goal: RewardGoal? = nil,
        balance: Int = 0
    ) {
        let name = goal?.name ?? ""
        let amount = goal?.targetAmount ?? 0

        let state = State(
            name: name,
            amount: amount,
            panel: goal == nil ? .amount : nil,
            wait: parts.wait
        )

        let baseline = RewardGoalDraft(name: name, targetAmount: amount)
        let input = Input(editingId: goal?.id, baseline: baseline, balance: balance)
        let output = Output(input: input, state: state)
        let source = Source(state: state, input: input, output: output, parts: parts)

        self.state = state
        self.input = input
        self.output = output
        self.flow = EditFlow(source: source)
        self.dependencies = parts
    }
}

extension AssetsRewardGoalEditModel {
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

public extension AssetsRewardGoalEditModel {
    @discardableResult
    func save() async -> Void? {
        await source.store()
    }

    func press(_ key: AmountCalculator.Key) {
        state.submodels.calculator.press(key)
    }
}

extension AssetsRewardGoalEditModel {
    static let deleteFailedMessage = "目標を削除できませんでした"
    static let saveFailedMessage = "目標を保存できませんでした"

    var source: Source {
        Source(state: state, input: input, output: output, parts: dependencies)
    }
}

extension AssetsRewardGoalEditModel.Source: EditFlowSource {
    var isEditing: Bool {
        input.editingId != nil
    }

    var isChanged: Bool {
        input.baseline != output.draft
    }

    var problem: String? {
        output.draft.problems.first?.message
    }

    func store() async -> Void? {
        do {
            try await dependencies.database.saveRewardGoal(
                output.draft,
                editing: input.editingId,
                at: dependencies.clock.now
            )

            return ()
        } catch {
            state.notices.error.show(AssetsRewardGoalEditModel.saveFailedMessage, for: error)
            return nil
        }
    }

    func remove() async throws -> Deletion? {
        guard let editingId = input.editingId else {
            return nil
        }

        try await dependencies.database.deleteRewardGoal(editingId)

        return nil
    }

    func deleteFailedMessage(for _: any Error) -> String {
        AssetsRewardGoalEditModel.deleteFailedMessage
    }
}
