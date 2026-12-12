import Core
import Observation

@MainActor
@Observable
public final class EntryPaymentModel {
    public let state: State
    public let output: Output

    init(
        input: EntryModel.Input,
        date: LocalDate
    ) {
        let state = State(date: date)

        self.state = state
        self.output = Output(input: input, state: state)
    }
}

extension EntryPaymentModel {
    func setDate(_ date: LocalDate) {
        state.payment.setDate(date)
    }

    func setWallet(_ id: Wallet.ID?) -> Bool {
        state.payment.setWallet(id)
    }

    func setDestination(_ id: Wallet.ID?) {
        state.payment.toWalletId = id
    }

    func setBillMonth(_ month: YearMonth?) {
        state.payment.billMonth = month
    }
}
