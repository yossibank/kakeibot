import GRDB

enum MigrationV046 {
    static func migrate(_ db: Database) throws {
        try db.alter(table: "entry") { table in
            table.drop(column: "refund_amount")
            table.drop(column: "refund_date")
        }
    }
}
