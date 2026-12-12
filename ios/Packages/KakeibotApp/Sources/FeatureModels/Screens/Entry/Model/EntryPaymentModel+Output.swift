import Core
import Store

public extension EntryPaymentModel {
    struct WalletSection {
        public let kind: Wallet.Kind
        public let wallets: [Wallet]
    }

    struct BalanceLine: Equatable {
        public let title: String
        public let amount: Int
    }

    @MainActor
    final class Output {
        let input: EntryModel.Input
        let state: State
        let feeChoicesCache = Derived<[Int]>()
        let balancesCache = Derived<[Wallet.ID: Int]>()

        init(
            input: EntryModel.Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension EntryPaymentModel.Output {
    var wallets: [Wallet] {
        let wallets = input.options?.wallets ?? []

        guard input.editingId != nil else {
            return wallets
        }

        let kept = [state.payment.walletId, state.payment.toWalletId]
            .compactMap(\.self)
            .filter { id in !wallets.contains { $0.id == id } }
            .compactMap { input.history?.wallets[$0] }

        return (wallets + kept).sorted { $0.sortOrder < $1.sortOrder }
    }

    var walletSections: [EntryPaymentModel.WalletSection] {
        Wallet.Kind.allCases.compactMap { kind in
            let wallets = wallets.filter { $0.kind == kind }

            return wallets.isEmpty
                ? nil
                : EntryPaymentModel.WalletSection(kind: kind, wallets: wallets)
        }
    }

    func icon(for wallet: Wallet) -> Icon? {
        input.options?.icons[wallet.iconId]
    }

    func isShared(_ wallet: Wallet) -> Bool {
        input.options?.sharedWalletIds.contains(wallet.id) ?? false
    }

    func wallet(_ id: Wallet.ID?) -> Wallet? {
        wallets.first { $0.id == id }
    }

    func balance(of wallet: Wallet) -> Int? {
        balances[wallet.id]
    }

    func balanceText(of wallet: Wallet) -> String? {
        guard let balance = balance(of: wallet) else {
            return nil
        }

        switch wallet.kind.role {
        case .loan: return "残り \(Yen.text(max(-balance, 0)))"
        case .investment: return "評価額 \(Yen.text(balance))"
        case .onHand, .card: return "残高 \(Yen.text(balance))"
        }
    }

    func currentLine(of wallet: Wallet) -> EntryPaymentModel.BalanceLine? {
        guard let balance = balance(of: wallet) else {
            return nil
        }

        switch wallet.kind.role {
        case .loan: return EntryPaymentModel.BalanceLine(title: "今の残り", amount: max(-balance, 0))
        case .investment: return EntryPaymentModel.BalanceLine(title: "今の評価額", amount: balance)
        case .onHand, .card: return EntryPaymentModel.BalanceLine(title: "残高", amount: balance)
        }
    }

    func idleAfterLine(
        of wallet: Wallet,
        isSource: Bool
    ) -> EntryPaymentModel.BalanceLine? {
        currentLine(of: wallet).map { current in
            EntryPaymentModel.BalanceLine(
                title: afterTitle(of: wallet, isSource: isSource),
                amount: current.amount
            )
        }
    }

    func afterTitle(
        of wallet: Wallet,
        isSource: Bool
    ) -> String {
        switch (wallet.kind.role, isSource) {
        case (.loan, false): "返済後"
        case (.investment, false): "積立後"
        default: "振替後"
        }
    }
}

private extension EntryPaymentModel.Output {
    var balances: [Wallet.ID: Int] {
        balancesCache.value {
            latestBalances
        }
    }

    var latestBalances: [Wallet.ID: Int] {
        guard let list = input.history else {
            return [:]
        }

        let editingId = input.editingId

        let entries = list.entries
            .filter { $0.id != editingId && !EntryModel.Output.isFee($0, of: editingId) }

        let related = Wallet.entriesByWallet(entries)
        let valuations = list.valuations
        let adjustments = list.adjustments
        let today = input.today

        let pairs = wallets.map { wallet in
            let balance = wallet.balance(
                with: related[wallet.id] ?? [],
                valuations: valuations,
                adjustments: adjustments,
                through: today
            )

            return (wallet.id, balance)
        }

        return Dictionary(uniqueKeysWithValues: pairs)
    }
}

extension EntryPaymentModel.WalletSection: Identifiable {
    public var id: Wallet.Kind {
        kind
    }
}
