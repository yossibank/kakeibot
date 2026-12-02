import Core
import Foundation
import GRDB

extension AppDatabase {
    enum Outcome {
        case applied
        case skipped
        case blocked
    }
}

public extension AppDatabase {
    func applySyncChanges(
        saved: [SyncRecord],
        deleted: [SyncRecordID],
        systemFields: [SyncRecordID: Data] = [:],
        owners: [String: String] = [:],
        at now: Date
    ) async throws {
        try await writer.write { db in
            let joinedIDs = Array(systemFields.keys)
            let sharedKeys = Self.sharedKeys(in: systemFields)

            let waitingIDs = try String.fetchAll(
                db,
                sql: "SELECT record_id FROM sync_waiting WHERE table_name = 'entry'"
            )

            let changedKeys = saved.map(\.key) + deleted.map(\.key)
            let changedEntryIDs = changedKeys.filter { $0.table == .entry }.map(\.id)
            let entryIDs = changedEntryIDs + waitingIDs
            let entriesBefore = try Self.cardEntries(entryIDs, in: db)
            var blocked: [SyncKey] = []
            var cardBills = CardBillChange(before: entriesBefore)

            try Self.setApplying(true, in: db)

            for record in Self.parentsFirst(saved) {
                let kept = sharedKeys.contains(record.key) ? record.removingLocalColumns() : record
                try Self.applySave(of: kept, in: db, at: now)
            }

            for (id, data) in systemFields {
                try Self.saveSystemFields(data, of: id, in: db)
            }

            try Self.joinSharedWallets(in: joinedIDs, owners: owners, db: db)
            try Self.retryWaiting(in: db, at: now)

            for id in Self.parentsLast(deleted) {
                if try Self.canApplyDeletion(of: id, in: db),
                   try !Self.applyDeletion(of: id.key, in: db) {
                    blocked.append(id.key)
                }

                try Self.removeSystemFields(of: id, in: db)
            }

            for key in blocked where try !Self.applyDeletion(of: key, in: db) {
                try Self.queue(key, in: db)
            }

            try Self.retryWaiting(in: db, at: now)
            cardBills.after = try Self.cardEntries(entryIDs, in: db)
            try Self.setApplying(false, in: db)
            try Self.recalculateCardBills(cardBills, in: db, at: now)
        }
    }
}

extension AppDatabase {
    static func removeWaiting(
        _ key: SyncKey,
        in db: Database
    ) throws {
        try db.execute(
            sql: "DELETE FROM sync_waiting WHERE table_name = ? AND record_id = ?",
            arguments: [key.table.rawValue, key.id]
        )
    }
}

private extension AppDatabase {
    static func cardEntries(
        _ ids: [String],
        in db: Database
    ) throws -> [Entry] {
        guard !ids.isEmpty else {
            return []
        }

        return try Entry
            .filter(ids.contains(Column("id")))
            .filter(
                sql: "wallet_id IN (SELECT to_wallet_id FROM recurring WHERE closing_day IS NOT NULL)"
            )
            .fetchAll(db)
    }

    static func parentsFirst(_ records: [SyncRecord]) -> [SyncRecord] {
        records.sorted { $0.key.table.parentOrder < $1.key.table.parentOrder }
    }

    static func parentsLast(_ ids: [SyncRecordID]) -> [SyncRecordID] {
        ids.sorted { $0.key.table.parentOrder > $1.key.table.parentOrder }
    }

    static func canApplyDeletion(
        of id: SyncRecordID,
        in db: Database
    ) throws -> Bool {
        let otherZones = try String.fetchAll(
            db,
            sql: """
            SELECT zone_name FROM sync_record
            WHERE table_name = ? AND record_id = ? AND zone_name <> ?
            """,
            arguments: [id.key.table.rawValue, id.key.id, id.zoneName]
        )

        guard !otherZones.isEmpty else {
            return true
        }

        return try saveZone(for: id.key, in: db) == id.zoneName
    }

    static func joinSharedWallets(
        in ids: [SyncRecordID],
        owners: [String: String],
        db: Database
    ) throws {
        let zoneNames = Set(ids.map(\.zoneName))
        var hasJoined = false

        for zoneName in zoneNames {
            guard let walletID = SyncZone.walletID(of: zoneName) else {
                continue
            }

            try db.execute(
                sql: """
                INSERT INTO sync_share (wallet_id, owner_name)
                SELECT id, ? FROM wallet WHERE id = ?
                ON CONFLICT DO NOTHING
                """,
                arguments: [owners[zoneName], walletID.description]
            )

            hasJoined = hasJoined || db.changesCount > 0
        }

        if hasJoined {
            try notifyShareChanges(in: db)
        }
    }

    static func applyDeletion(
        of key: SyncKey,
        in db: Database
    ) throws -> Bool {
        try removeWaiting(key, in: db)

        do {
            try db.inSavepoint {
                try deleteLocalRow(for: key, in: db)
                return .commit
            }

            return true
        } catch let error as DatabaseError where error.resultCode == .SQLITE_CONSTRAINT {
            return false
        }
    }

    static func retryWaiting(
        in db: Database,
        at now: Date
    ) throws {
        var progressed = true

        while progressed {
            let rows = try Row.fetchAll(
                db,
                sql: "SELECT table_name, record_id, fields FROM sync_waiting"
            )

            let waiting = rows.compactMap(SyncRecord.init(waiting:))
            let records = parentsFirst(waiting)

            progressed = false

            for record in records {
                guard try save(record, in: db, at: now) != .blocked else {
                    continue
                }

                try removeWaiting(record.key, in: db)
                progressed = true
            }
        }
    }
}

private extension SyncRecord {
    init?(waiting row: Row) {
        guard
            let table = SyncTable(rawValue: row["table_name"]),
            let fields = (row["fields"] as String).data(using: .utf8),
            let values = try? JSONDecoder().decode([String: SyncValue].self, from: fields)
        else {
            return nil
        }

        let key = SyncKey(table: table, id: row["record_id"])

        self.init(
            key: key,
            values: values
        )
    }
}
