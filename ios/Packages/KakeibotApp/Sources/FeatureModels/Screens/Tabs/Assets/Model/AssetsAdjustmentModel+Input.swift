import Core
import Foundation
import Observation
import Store

public extension AssetsAdjustmentModel {
    @MainActor
    @Observable
    final class Input {
        public let wallet: Wallet
        public let balance: Int

        let today: LocalDate

        init(
            wallet: Wallet,
            balance: Int,
            today: LocalDate
        ) {
            self.wallet = wallet
            self.balance = balance
            self.today = today
        }
    }
}
