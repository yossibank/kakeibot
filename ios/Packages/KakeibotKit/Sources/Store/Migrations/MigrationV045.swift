import GRDB

enum MigrationV045 {
    static func migrate(_ db: Database) throws {
        try db.alter(table: "entry") { table in
            table.add(column: "refund_amount", .integer)
                .notNull()
                .defaults(to: 0)
                .check { $0 >= 0 }

            table.add(column: "refund_date", .text)
        }
    }
}
