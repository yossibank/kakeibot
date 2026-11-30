import Core
import Foundation
import GRDB

public extension AppDatabase {
    func syncActivityUpdates() -> some AsyncSequence<SyncActivity, any Error> {
        let regions = Self.syncChangeRegions + [Table("sync_state"), Table("sync_share")]

        return ValueObservation
            .tracking(regions: regions) { db in
                let enabled = try Bool.fetchOne(db, sql: "SELECT enabled FROM sync_state")

                let sharing = try Bool.fetchOne(
                    db,
                    sql: """
                    SELECT EXISTS (SELECT 1 FROM sync_share)
                        OR (NOT enabled AND EXISTS (SELECT 1 FROM sync_change))
                    FROM sync_state
                    """
                )

                return SyncActivity(
                    isSyncEnabled: enabled ?? false,
                    isSharing: sharing ?? false
                )
            }
            .removeDuplicates()
            .values(in: writer)
    }

    func queueAllForSync() async throws {
        try await writer.write { db in
            try Self.queueAll(in: db)
        }
    }

    func syncSaveZone(for key: SyncKey) async throws -> String {
        try await writer.read { db in
            try Self.saveZone(for: key, in: db)
        }
    }

    func pendingSyncChanges() async throws -> [SyncChange] {
        try await writer.read { db in
            try Self.pendingChanges(in: db)
        }
    }

    func pendingSyncCountUpdates() -> some AsyncSequence<Int, any Error> {
        ValueObservation
            .tracking(regions: Self.syncChangeRegions) { db in
                try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM sync_change") ?? 0
            }
            .removeDuplicates()
            .values(in: writer)
    }

    func syncChangeUpdates() -> some AsyncSequence<Void, any Error> {
        ValueObservation
            .tracking(regions: Self.syncChangeRegions) { db in
                try String.fetchAll(
                    db,
                    sql: "SELECT table_name || '/' || record_id || '/' || version FROM sync_change"
                )
            }
            .removeDuplicates()
            .values(in: writer)
            .map { _ in }
    }

    func removeSyncChanges(_ changes: [SyncChange]) async throws {
        try await writer.write { db in
            for change in changes {
                try db.execute(
                    sql: """
                    DELETE FROM sync_change
                    WHERE table_name = ? AND record_id = ? AND version = ?
                    """,
                    arguments: [change.key.table.rawValue, change.key.id, change.version]
                )
            }

            try db.notifyChanges(in: Table("sync_change"))
        }
    }

    func syncRecord(for key: SyncKey) async throws -> SyncRecord? {
        try await writer.read { db in
            try Self.localRow(for: key, in: db).map { row in
                SyncRecord(key: key, row: row)
            }
        }
    }

    func syncEngineState(isShared: Bool) async throws -> Data? {
        try await writer.read { db in
            try Data.fetchOne(db, sql: "SELECT \(Self.engineStateColumn(isShared)) FROM sync_state")
        }
    }

    func saveSyncEngineState(
        _ state: Data?,
        isShared: Bool
    ) async throws {
        try await writer.write { db in
            try db.execute(
                sql: "UPDATE sync_state SET \(Self.engineStateColumn(isShared)) = ?",
                arguments: [state]
            )
        }
    }

    func syncShareOwners() async throws -> [String: String] {
        try await writer.read { db in
            let rows = try Row.fetchAll(
                db,
                sql: "SELECT wallet_id, owner_name FROM sync_share WHERE owner_name IS NOT NULL"
            )

            let pairs = rows.map { row in
                (SyncZone.wallet(row["wallet_id"]), row["owner_name"] as String)
            }

            return Dictionary(uniqueKeysWithValues: pairs)
        }
    }
}

extension AppDatabase {
    static let removeOwnWaitingSQL = """
    DELETE FROM sync_waiting
    WHERE NOT EXISTS (
        SELECT 1 FROM sync_share WHERE sync_waiting.fields LIKE '%' || sync_share.wallet_id || '%'
    ) AND NOT EXISTS (
        SELECT 1 FROM category JOIN sync_share ON sync_share.wallet_id = category.wallet_id
        WHERE sync_waiting.fields LIKE '%' || category.id || '%'
    ) AND NOT EXISTS (
        SELECT 1 FROM sync_record
        WHERE sync_record.table_name = sync_waiting.table_name
            AND sync_record.record_id = sync_waiting.record_id
            AND sync_record.zone_name <> '\(SyncZone.own)'
    )
    """

    static let foreignZones = """
    SELECT \(SyncZone.walletZoneSQL) FROM sync_share WHERE owner_name IS NOT NULL
    """

    static func setApplying(
        _ applying: Bool,
        in db: Database
    ) throws {
        try db.execute(sql: "UPDATE sync_state SET applying = ?", arguments: [applying])
    }

    static func withApplying<Result>(
        _ applying: Bool,
        in db: Database,
        _ body: () throws -> Result
    ) throws -> Result {
        try setApplying(applying, in: db)

        let result = try body()

        try setApplying(!applying, in: db)

        return result
    }

    static func saveZone(
        for key: SyncKey,
        in db: Database
    ) throws -> String {
        try syncSharedWallet(for: key, in: db).map(SyncZone.wallet) ?? SyncZone.own
    }

    static func localRow(
        for key: SyncKey,
        in db: Database
    ) throws -> Row? {
        try Row.fetchOne(
            db,
            sql: "SELECT * FROM \(key.table.rawValue) WHERE \(key.table.keyColumn) = ?",
            arguments: [key.id]
        )
    }

    static func deleteLocalRow(
        for key: SyncKey,
        in db: Database
    ) throws {
        try db.execute(
            sql: "DELETE FROM \(key.table.rawValue) WHERE \(key.table.keyColumn) = ?",
            arguments: [key.id]
        )
    }

    static func queueAll(in db: Database) throws {
        for table in SyncTable.allCases {
            let ids = try localIDs(in: table, db: db)

            for id in ids {
                let key = SyncKey(table: table, id: id)
                try queue(key, in: db)
            }
        }
    }

    static func localIDs(
        in table: SyncTable,
        db: Database
    ) throws -> [String] {
        let ids = try String.fetchAll(db, sql: "SELECT \(table.keyColumn) FROM \(table.rawValue)")

        guard table == .setting else {
            return ids
        }

        return ids.filter { !SyncTable.localSettingKeys.contains($0) }
    }

    static func engineStateColumn(_ isShared: Bool) -> String {
        isShared ? "shared_engine_state" : "engine_state"
    }
}

private extension AppDatabase {
    static var syncChangeRegions: [Table<Row>] {
        let names = SyncTable.allCases.map(\.rawValue) + ["sync_change"]
        return names.map { Table($0) }
    }
}
