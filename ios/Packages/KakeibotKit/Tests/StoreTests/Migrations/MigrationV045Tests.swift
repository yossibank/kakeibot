import GRDB
@testable import Store
import Testing

struct MigrationV045Tests {
    @Test
    func addsRefundAsNoneByDefault() throws {
        let queue = try DatabaseQueue()
        let migrator = AppDatabase.migrator

        try migrator.migrate(queue, upTo: "v44")
        try migrator.migrate(queue)

        let columns = try queue.read { db in
            try db.columns(in: "entry")
        }

        let amount = columns.first { $0.name == "refund_amount" }
        let date = columns.first { $0.name == "refund_date" }

        #expect(amount?.isNotNull == true)
        #expect(amount?.defaultValueSQL == "0")
        #expect(date?.isNotNull == false)
    }
}
