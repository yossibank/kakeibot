import GRDB
@testable import Store
import Testing

struct MigrationV046Tests {
    @Test
    func dropsRefundKeepingEntryAndReceivedAdjustment() throws {
        let queue = try DatabaseQueue()
        let migrator = AppDatabase.migrator

        try migrator.migrate(queue, upTo: "v45")
        try queue.write { db in
            try db.execute(sql: Self.insertRows)
        }
        try migrator.migrate(queue)

        let columns = try queue.read { db in
            try db.columns(in: "entry").map(\.name)
        }
        let paid = try queue.read { db in
            try Int.fetchOne(db, sql: "SELECT amount FROM entry WHERE id = 'e1'")
        }
        let received = try queue.read { db in
            try Int.fetchOne(db, sql: "SELECT amount FROM adjustment WHERE id = 'e1'")
        }

        #expect(!columns.contains("refund_amount"))
        #expect(!columns.contains("refund_date"))
        #expect(paid == 20000)
        #expect(received == 15000)
    }
}

private extension MigrationV046Tests {
    static let timestamps = "'2026-12-12T00:00:00Z', '2026-12-12T00:00:00Z'"

    static let insertRows = """
    INSERT INTO icon (id, emoji, text, color, created_at, updated_at)
    VALUES ('i1', '🍽️', NULL, '#000000', \(timestamps));
    INSERT INTO wallet (id, name, kind, icon_id, initial_balance, sort_order, created_at, updated_at)
    VALUES ('w1', '財布', 'cash', 'i1', 0, 0, \(timestamps));
    INSERT INTO category (id, kind, name, icon_id, sort_order, created_at, updated_at)
    VALUES ('c1', 'expense', '食費', 'i1', 0, \(timestamps));
    INSERT INTO entry (id, type, amount, category_id, wallet_id, date, refund_amount, refund_date, created_at, updated_at)
    VALUES ('e1', 'expense', 20000, 'c1', 'w1', '2026-12-10', 15000, '2026-12-12', \(timestamps));
    INSERT INTO adjustment (id, wallet_id, date, amount, created_at, updated_at)
    VALUES ('e1', 'w1', '2026-12-12', 15000, \(timestamps));
    """
}
