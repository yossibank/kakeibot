import Core
import Foundation
import GRDB

extension AppDatabase {
    static func applySave(
        of record: SyncRecord,
        in db: Database,
        at now: Date
    ) throws {
        guard try save(record, in: db, at: now) == .blocked else {
            try removeWaiting(record.key, in: db)
            return
        }

        let data = try JSONEncoder().encode(record.values)
        let fields = String(decoding: data, as: UTF8.self)

        try db.execute(
            sql: """
            INSERT INTO sync_waiting (table_name, record_id, fields) VALUES (?, ?, ?)
            ON CONFLICT (table_name, record_id) DO UPDATE SET fields = excluded.fields
            """,
            arguments: [
                record.key.table.rawValue,
                record.key.id,
                fields
            ]
        )
    }

    static func save(
        _ received: SyncRecord,
        in db: Database,
        at now: Date
    ) throws -> Outcome {
        let record = try receivedTransfer(received, in: db, at: now)
        let table = record.key.table
        let names = try db.columns(in: table.rawValue).map(\.name)
        let columns = Set(names)
        let values = record.values.filter { columns.contains($0.key) && $0.key != table.keyColumn }

        guard try isNewer(record, in: db) else {
            return .skipped
        }

        guard let losers = try conflictLosers(against: record, columns: columns, in: db) else {
            return .blocked
        }

        do {
            try db.inSavepoint {
                try remove(losers, of: table, in: db)
                try upsert(record.key, values: values, in: db)
                return .commit
            }

            return .applied
        } catch let error as DatabaseError where error.resultCode == .SQLITE_CONSTRAINT {
            return .blocked
        }
    }

    static func isNewer(
        _ record: SyncRecord,
        in db: Database
    ) throws -> Bool {
        guard let row = try localRow(for: record.key, in: db) else {
            return try !isPending(record.key, in: db)
        }

        guard
            record.key.table.hasUpdatedAt,
            case let .text(incoming) = record.values["updated_at"],
            let local = row["updated_at"] as String?
        else {
            return true
        }

        return incoming >= local
    }

    static func isPending(
        _ key: SyncKey,
        in db: Database
    ) throws -> Bool {
        try Bool.fetchOne(
            db,
            sql: "SELECT EXISTS (SELECT 1 FROM sync_change WHERE table_name = ? AND record_id = ?)",
            arguments: [key.table.rawValue, key.id]
        ) ?? false
    }

    static func upsert(
        _ key: SyncKey,
        values: [String: SyncValue],
        in db: Database
    ) throws {
        let names = [key.table.keyColumn] + values.keys.sorted()
        let placeholders = Array(repeating: "?", count: names.count).joined(separator: ", ")
        let updates = values.keys.sorted().map { "\($0) = excluded.\($0)" }
        let action = updates.isEmpty ? "NOTHING" : "UPDATE SET " + updates.joined(separator: ", ")
        let sortedValues = values.keys.sorted().compactMap { values[$0]?.databaseValue }
        let databaseValues = [key.id.databaseValue] + sortedValues
        let arguments = StatementArguments(databaseValues)

        try db.execute(
            sql: """
            INSERT INTO \(key.table.rawValue) (\(names.joined(separator: ", ")))
            VALUES (\(placeholders))
            ON CONFLICT (\(key.table.keyColumn)) DO \(action)
            """,
            arguments: arguments
        )
    }
}
