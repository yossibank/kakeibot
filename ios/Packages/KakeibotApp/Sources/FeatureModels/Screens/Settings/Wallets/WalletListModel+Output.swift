import Core
import Foundation
import Observation
import Store

public extension WalletListModel {
    @MainActor
    final class Output: SettingsBoardOutput {
        public let state: SettingsBoardMovingState<Wallet.ID>

        let input: SettingsBoardSnapshotInput<EntryList>

        init(
            input: SettingsBoardSnapshotInput<EntryList>,
            state: SettingsBoardMovingState<Wallet.ID>
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension WalletListModel.Output {
    var items: [Wallet] {
        let wallets = input.snapshot?.wallets.values ?? [:].values
        return wallets.sorted { $0.sortOrder < $1.sortOrder }
    }

    func icon(for wallet: Wallet) -> Icon? {
        input.snapshot?.icons[wallet.iconId]
    }

    func needsHideConfirmation(of wallet: Wallet) -> Bool {
        (input.snapshot?.balance(of: wallet) ?? wallet.balance(with: [])) != 0
    }

    func hasEntries(_ wallet: Wallet) -> Bool {
        input.snapshot.map { WalletEditModel.hasEntries(of: wallet, in: $0) } ?? false
    }

    func balance(
        of wallet: Wallet,
        through today: LocalDate
    ) -> Int {
        input.snapshot?.balance(of: wallet, through: today) ?? wallet.balance(with: [])
    }

    func isShared(_ wallet: Wallet) -> Bool {
        input.snapshot?.isShared(wallet) == true
    }
}
