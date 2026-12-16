import Core

public extension HomeModel {
    static let walletLimit = 4
}

public extension HomeModel.Output {
    var walletBalances: [HomeWalletBalance] {
        guard let list = input.list.value else {
            return []
        }

        return list.wallets.values
            .filter { $0.archivedAt == nil && !Self.assetWalletKinds.contains($0.kind) }
            .sorted { $0.sortOrder < $1.sortOrder }
            .prefix(HomeModel.walletLimit)
            .map { wallet in
                HomeWalletBalance(
                    id: wallet.id,
                    name: wallet.name,
                    icon: list.icons[wallet.iconId],
                    balance: list.balance(of: wallet, through: input.today)
                )
            }
    }
}

private extension HomeModel.Output {
    static let assetWalletKinds: Set<Wallet.Kind> = [.investment, .loan]
}
