import Foundation
import GRDB
@testable import Store
import Testing

struct AppDatabaseTests {
    @Test
    func createsEveryTable() throws {
        let database = try AppDatabase.inMemory()

        let tables = try database.writer.read { db in
            try String.fetchSet(db, sql: Self.tableQuery)
        }

        #expect(tables == Self.tables)
    }

    @Test
    func completesEveryMigration() throws {
        let database = try AppDatabase.inMemory()
        let migrator = AppDatabase.migrator

        let completed = try database.writer.read { db in
            try migrator.hasCompletedMigrations(db)
        }

        #expect(completed)
    }

    @Test
    func reloadsOnlyAfterOtherConnectionsWrite() async throws {
        let directory = URL.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        defer {
            try? FileManager.default.removeItem(at: directory)
        }

        let path = directory.appending(path: "test.sqlite").path(percentEncoded: false)
        let database = try AppDatabase(DatabasePool(path: path))
        let other = try AppDatabase(DatabasePool(path: path))

        let first = try await database.reloadAfterOtherProcesses()
        let unchanged = try await database.reloadAfterOtherProcesses()

        try await database.setSetting(.onboardingCompleted, to: true)
        let ownWrite = try await database.reloadAfterOtherProcesses()

        try await other.setSetting(.onboardingCompleted, to: false)
        let otherWrite = try await database.reloadAfterOtherProcesses()
        let seen = try await database.reloadAfterOtherProcesses()

        #expect(first)
        #expect(!unchanged)
        #expect(!ownWrite)
        #expect(otherWrite)
        #expect(!seen)
    }
}

private extension AppDatabaseTests {
    static let tableQuery = """
    SELECT name FROM sqlite_master
    WHERE type = 'table' AND name NOT LIKE 'sqlite_%' AND name NOT LIKE 'grdb_%'
    """

    static let tables: Set = [
        "adjustment",
        "budget",
        "calendar_stamp",
        "category",
        "entry",
        "entry_item",
        "icon",
        "item_name",
        "no_spend_day",
        "recurring",
        "review_comment",
        "review_goal",
        "reward_goal",
        "reward_log",
        "reward_rule",
        "setting",
        "shelf_icon",
        "sync_change",
        "sync_record",
        "sync_share",
        "sync_state",
        "sync_waiting",
        "tag",
        "template",
        "theme",
        "valuation",
        "wallet"
    ]
}
