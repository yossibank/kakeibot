import Core
import Foundation
import Observation
import Store

public extension AssetsAdjustmentModel {
    @MainActor
    @Observable
    final class Input {
        public let wallet: Wallet
        public let icon: Icon?
        public let balance: Int

        let today: LocalDate

        init(
            wallet: Wallet,
            icon: Icon?,
            balance: Int,
            today: LocalDate
        ) {
            self.wallet = wallet
            self.icon = icon
            self.balance = balance
            self.today = today
        }
    }
}
