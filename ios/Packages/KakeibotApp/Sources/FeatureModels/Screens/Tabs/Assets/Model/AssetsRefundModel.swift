import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class AssetsRefundModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output
    public let flow: EditFlow<Void>

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        row: EntryRowItem,
        wallets: [Wallet],
        today: LocalDate
    ) {
        let state = State(walletId: wallets.first?.id, date: today, wait: parts.wait)
        let input = Input(row: row, wallets: wallets, today: today)
        let output = Output(input: input, state: state)
        let source = Source(state: state, input: input, output: output, dependencies: parts)

        self.state = state
        self.input = input
        self.output = output
        self.flow = EditFlow(source: source)
        self.dependencies = parts
    }
}

extension AssetsRefundModel {
    @MainActor
    struct Source {
        let state: State
        let input: Input
        let output: Output
        let dependencies: ScreenParts
    }
}

extension AssetsRefundModel {
    static let saveFailedMessage = "受け取りを記録できませんでした"
}

extension AssetsRefundModel.Source: EditFlowSource {
    var isEditing: Bool {
        false
    }

    var isChanged: Bool {
        false
    }

    var problem: String? {
        output.problem
    }

    func store() async -> Void? {
        guard let walletId = state.fields.walletId else {
            return nil
        }

        do {
            try await dependencies.database.receiveRefund(
                of: input.row.id,
                to: walletId,
                on: state.fields.date,
                at: dependencies.clock.now
            )

            return ()
        } catch {
            state.notices.error.show(AssetsRefundModel.saveFailedMessage, for: error)
            return nil
        }
    }
}
