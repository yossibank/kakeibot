import Core
import Foundation
import GRDB

public extension AppDatabase {
    func walletShareUpdates() -> some AsyncSequence<[WalletShare], any Error> {
        ValueObservation
            .tracking { db in
                try Self.walletShares(in: db)
            }
            .removeDuplicates()
            .values(in: writer)
    }

    func joinedShareUpdates() -> some AsyncSequence<[JoinedShare], any Error> {
        ValueObservation
            .tracking { db in
                try Self.joinedShares(in: db)
            }
            .removeDuplicates()
            .values(in: writer)
    }
}

extension AppDatabase {
    static func walletShares(in db: Database) throws -> [WalletShare] {
        let rows = try Row.fetchAll(
            db,
            sql: """
            SELECT wallet.*, sync_share.wallet_id IS NOT NULL AS is_shared FROM wallet
            LEFT JOIN sync_share ON sync_share.wallet_id = wallet.id
            WHERE sync_share.owner_name IS NULL
                AND (wallet.archived_at IS NULL OR sync_share.wallet_id IS NOT NULL)
            ORDER BY wallet.sort_order, wallet.created_at
            """
        )

        let wallets = try rows.map { try Wallet(row: $0) }
        let iconIds = wallets.map(\.iconId)
        let iconsByID = try Icon.byID(iconIds, in: db)

        return zip(wallets, rows).map { wallet, row in
            WalletShare(wallet: wallet, icon: iconsByID[wallet.iconId], isShared: row["is_shared"])
        }
    }

    static func joinedShares(in db: Database) throws -> [JoinedShare] {
        let rows = try Row.fetchAll(
            db,
            sql: """
            SELECT wallet.*, sync_share.owner_name AS share_owner FROM wallet
            JOIN sync_share ON sync_share.wallet_id = wallet.id
            WHERE sync_share.owner_name IS NOT NULL
            ORDER BY wallet.sort_order, wallet.created_at
            """
        )

        let wallets = try rows.map { try Wallet(row: $0) }
        let iconIds = wallets.map(\.iconId)
        let iconsByID = try Icon.byID(iconIds, in: db)

        return zip(wallets, rows).map { wallet, row in
            JoinedShare(
                wallet: wallet,
                icon: iconsByID[wallet.iconId],
                ownerName: row["share_owner"]
            )
        }
    }

    static func shareCandidates(
        for key: SyncKey,
        in db: Database
    ) throws -> [String] {
        switch key.table {
        case .wallet:
            [key.id]

        case .valuation:
            try walletColumns("SELECT wallet_id FROM valuation WHERE id = ?", key.id, in: db)

        case .adjustment:
            try walletColumns(
                "SELECT wallet_id FROM adjustment WHERE id = ?",
                key.id,
                in: db
            )

        case .entry:
            try walletColumns(
                "SELECT wallet_id, to_wallet_id FROM entry WHERE id = ?",
                key.id,
                in: db
            )

        case .entryItem:
            try walletColumns(
                """
                SELECT entry.wallet_id, entry.to_wallet_id FROM entry_item
                JOIN entry ON entry.id = entry_item.entry_id
                WHERE entry_item.id = ?
                """,
                key.id,
                in: db
            )

        case .category:
            try walletColumns("SELECT wallet_id FROM category WHERE id = ?", key.id, in: db)

        case .tag:
            try walletColumns(
                """
                SELECT category.wallet_id FROM tag
                JOIN category ON category.id = tag.category_id
                WHERE tag.id = ?
                """,
                key.id,
                in: db
            )

        case .icon:
            try iconWallets(key.id, in: db)

        default:
            []
        }
    }

    static func walletColumns(
        _ sql: String,
        _ id: String,
        in db: Database
    ) throws -> [String] {
        guard let row = try Row.fetchOne(db, sql: sql, arguments: [id]) else {
            return []
        }

        return row.columnNames.compactMap { row[$0] as String? }
    }

    static func iconWallets(
        _ id: String,
        in db: Database
    ) throws -> [String] {
        let wallets = try String.fetchAll(
            db,
            sql: "SELECT id FROM wallet WHERE icon_id = ? ORDER BY id",
            arguments: [id]
        )

        let categories = try String.fetchAll(
            db,
            sql: """
            SELECT wallet_id FROM category
            WHERE icon_id = ? AND wallet_id IS NOT NULL
            ORDER BY wallet_id
            """,
            arguments: [id]
        )

        return wallets + categories
    }
}
