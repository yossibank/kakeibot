import Core
import Store

public extension EntryPaymentModel {
    struct TransferRoute: Hashable {
        public let walletId: Wallet.ID
        public let toWalletId: Wallet.ID
    }
}

public extension EntryPaymentModel {
    static let recentTransferLimit = 3
    static let frequentRouteLimit = 6
}

public extension EntryPaymentModel.Output {
    var recentTransfers: [Entry] {
        let fees = feesByTransfer
        var seen: Set<String> = []

        let unique = manualTransfers.filter { entry in
            let route = "\(entry.walletId)>\(String(describing: entry.toWalletId))"
            let key = "\(route)>\(entry.amount)>\(fees[entry.id] ?? 0)"
            return seen.insert(key).inserted
        }

        return Array(unique.prefix(EntryPaymentModel.recentTransferLimit))
    }

    var frequentRoutes: [EntryPaymentModel.TransferRoute] {
        let routes = manualTransfers.compactMap(Self.route(of:))
        let counts = Dictionary(routes.map { ($0, 1) }, uniquingKeysWith: +)
        var seen: Set<EntryPaymentModel.TransferRoute> = []
        let ordered = routes.filter { seen.insert($0).inserted }

        let sorted = ordered.enumerated().sorted { lhs, rhs in
            let left = counts[lhs.element, default: 0]
            let right = counts[rhs.element, default: 0]
            return left == right ? lhs.offset < rhs.offset : left > right
        }

        return sorted.prefix(EntryPaymentModel.frequentRouteLimit).map(\.element)
    }

    var feeChoices: [Int] {
        feeChoicesCache.value {
            recentFeeChoices
        }
    }

    func fee(of transfer: Entry) -> Int {
        let entries = input.history?.entries ?? []
        return entries.first { $0.transferId == transfer.id }?.amount ?? 0
    }
}

private extension EntryPaymentModel.Output {
    var manualTransfers: [Entry] {
        let shown = Set(wallets.map(\.id))
        let editingId = input.editingId

        return (input.history?.entries ?? [])
            .filter { entry in
                entry.type == .transfer
                    && entry.recurringId == nil
                    && entry.id != editingId
                    && shown.contains(entry.walletId)
                    && entry.toWalletId.map(shown.contains) == true
            }
            .sorted { $0.createdAt > $1.createdAt }
    }

    var feesByTransfer: [Entry.ID: Int] {
        let fees = (input.history?.entries ?? []).compactMap { entry in
            entry.transferId.map { ($0, entry.amount) }
        }

        return Dictionary(fees) { first, _ in first }
    }

    var recentFeeChoices: [Int] {
        let used = (input.history?.entries ?? [])
            .lazy
            .filter { $0.transferId != nil }
            .sorted { $0.createdAt > $1.createdAt }
            .map(\.amount)

        var seen: Set<Int> = []
        let ordered = (used + Entry.feeChoices).filter { seen.insert($0).inserted }

        return Array(ordered.prefix(Entry.feeChoices.count))
    }

    static func route(of entry: Entry) -> EntryPaymentModel.TransferRoute? {
        entry.toWalletId.map { EntryPaymentModel.TransferRoute(
            walletId: entry.walletId,
            toWalletId: $0
        ) }
    }
}
