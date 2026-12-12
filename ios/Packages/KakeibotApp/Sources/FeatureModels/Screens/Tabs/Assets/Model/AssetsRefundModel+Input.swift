import Core
import Observation

public extension AssetsRefundModel {
    @MainActor
    @Observable
    final class Input {
        public let row: EntryRowItem
        public let wallets: [Wallet]
        public let today: LocalDate

        init(
            row: EntryRowItem,
            wallets: [Wallet],
            today: LocalDate
        ) {
            self.row = row
            self.wallets = wallets
            self.today = today
        }
    }
}
