import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class AssetsAdjustmentModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output
    public let flow: EditFlow<Void>

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        wallet: Wallet,
        balance: Int,
        today: LocalDate
    ) {
        let state = State(wait: parts.wait)
        let input = Input(wallet: wallet, balance: balance, today: today)
        let output = Output(input: input, state: state)
        let source = Source(state: state, input: input, output: output, parts: parts)

        self.state = state
        self.input = input
        self.output = output
        self.flow = EditFlow(source: source)
        self.dependencies = parts
    }
}

extension AssetsAdjustmentModel {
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

public extension AssetsAdjustmentModel {
    @discardableResult
    func save() async -> Void? {
        await source.store()
    }

    func press(_ key: AmountCalculator.Key) {
        state.submodels.calculator.press(key)
    }
}

extension AssetsAdjustmentModel {
    static let saveFailedMessage = "残高を合わせられませんでした"

    var source: Source {
        Source(state: state, input: input, output: output, parts: dependencies)
    }
}

extension AssetsAdjustmentModel.Source: EditFlowSource {
    var isEditing: Bool {
        false
    }

    var isChanged: Bool {
        state.submodels.calculator.amount != 0
    }

    var problem: String? {
        output.canSave ? nil : output.differenceNote
    }

    func store() async -> Void? {
        guard output.canSave else {
            return nil
        }

        do {
            try await dependencies.database.saveAdjustment(
                output.difference,
                of: input.wallet.id,
                on: input.today,
                at: dependencies.clock.now
            )

            return ()
        } catch {
            state.notices.error.show(AssetsAdjustmentModel.saveFailedMessage, for: error)
            return nil
        }
    }
}
