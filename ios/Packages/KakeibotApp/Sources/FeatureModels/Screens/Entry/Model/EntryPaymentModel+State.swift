import Core
import Observation

public extension EntryPaymentModel {
    struct Payment: Equatable {
        public internal(set) var toWalletId: Wallet.ID?
        public internal(set) var billMonth: YearMonth?

        public private(set) var date: LocalDate
        public private(set) var walletId: Wallet.ID?

        init(date: LocalDate) {
            self.date = date
        }
    }

    @MainActor
    @Observable
    final class State {
        public internal(set) var payment: Payment

        init(date: LocalDate) {
            self.payment = Payment(date: date)
        }
    }
}

extension EntryPaymentModel.Payment {
    mutating func setDate(_ date: LocalDate) {
        guard date != self.date else {
            return
        }

        self.date = date
        billMonth = nil
    }

    mutating func setWallet(_ id: Wallet.ID?) -> Bool {
        guard id != walletId else {
            return false
        }

        walletId = id
        billMonth = nil

        return true
    }
}
