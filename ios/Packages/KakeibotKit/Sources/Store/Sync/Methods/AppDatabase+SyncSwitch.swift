import Core
import Foundation
import GRDB

public extension AppDatabase {
    func isSyncEnabled() async throws -> Bool {
        try await writer.read { db in
            try Bool.fetchOne(db, sql: "SELECT enabled FROM sync_state") ?? false
        }
    }

    func hasEntries() async throws -> Bool {
        try await writer.read { db in
            try Bool.fetchOne(db, sql: "SELECT EXISTS (SELECT 1 FROM entry)") ?? false
        }
    }

    func turnOnSync() async throws {
        try await writer.write { db in
            try Self.clearOwnSync(in: db)
            try db.execute(sql: Self.turnOnSQL)
            try Self.queueAll(in: db)
        }
    }

    func turnOnSyncReplacingLocal() async throws {
        try await writer.write { db in
            try Self.withApplying(true, in: db) {
                for table in SyncTable.allCases.reversed() {
                    let ids = try Self.localIDs(in: table, db: db)

                    for id in ids {
                        let key = SyncKey(table: table, id: id)
                        try Self.deleteLocalRow(for: key, in: db)
                    }
                }

                try Self.clearSync(in: db)
                try db.execute(sql: Self.turnOnSQL)
            }
        }
    }

    func turnOffSync() async throws {
        try await writer.write { db in
            try Self.turnOff(because: nil, in: db)
        }
    }

    func turnOffSync(because reason: SyncStopReason) async throws {
        try await writer.write { db in
            try Self.turnOff(because: reason, in: db)
        }
    }

    func turnOffSyncForAccountChange(_ reason: SyncStopReason) async throws {
        try await writer.write { db in
            try db.execute(
                sql: """
                DELETE FROM sync_record WHERE zone_name IN (
                    SELECT \(SyncZone.walletZoneSQL) FROM sync_share WHERE owner_name IS NULL
                )
                """
            )

            try db.execute(sql: "DELETE FROM sync_share WHERE owner_name IS NULL")
            try Self.notifyShareChanges(in: db)
            try Self.turnOff(because: reason, in: db)
        }
    }

    func resetSync(isShared: Bool) async throws {
        try await writer.write { db in
            try db.execute(sql: "UPDATE sync_state SET \(Self.engineStateColumn(isShared)) = NULL")

            try db.execute(
                sql: """
                DELETE FROM sync_record
                WHERE (zone_name IN (\(Self.foreignZones))) = ?
                """,
                arguments: [isShared]
            )
        }
    }
}

extension AppDatabase {
    static let turnOnSQL = """
    UPDATE sync_state SET enabled = 1, stop_reason = NULL, send_problem = NULL, fetching = 1
    """

    static func turnOff(
        because reason: SyncStopReason?,
        in db: Database
    ) throws {
        try db.execute(
            sql: """
            UPDATE sync_state SET
                enabled = 0,
                stop_reason = CASE WHEN enabled = 1 OR ?1 IS NULL THEN ?1 ELSE stop_reason END,
                send_problem = NULL,
                fetching = 0,
                synced_at = NULL
            """,
            arguments: [reason?.rawValue]
        )

        try clearOwnSync(in: db)
    }

    static func clearSync(in db: Database) throws {
        try db.execute(sql: "UPDATE sync_state SET engine_state = NULL, shared_engine_state = NULL")
        try db.execute(sql: "DELETE FROM sync_record")
        try db.execute(sql: "DELETE FROM sync_change")
        try db.execute(sql: "DELETE FROM sync_waiting")
        try db.notifyChanges(in: Table("sync_change"))
    }

    static func clearOwnSync(in db: Database) throws {
        let ownOnly = try pendingChanges(in: db).filter { change in
            (change.saveZone ?? SyncZone.own) == SyncZone.own
                && change.deleteZones.allSatisfy { $0 == SyncZone.own }
        }

        for change in ownOnly {
            try db.execute(
                sql: "DELETE FROM sync_change WHERE table_name = ? AND record_id = ?",
                arguments: [change.key.table.rawValue, change.key.id]
            )
        }

        try db.execute(sql: "UPDATE sync_state SET engine_state = NULL")

        try db.execute(
            sql: "DELETE FROM sync_record WHERE zone_name = ?",
            arguments: [SyncZone.own]
        )

        try db.execute(sql: removeOwnWaitingSQL)
        try db.notifyChanges(in: Table("sync_change"))
    }

    func setSyncEnabled(_ enabled: Bool) async throws {
        try await writer.write { db in
            try db.execute(sql: "UPDATE sync_state SET enabled = ?", arguments: [enabled])
        }
    }
}
