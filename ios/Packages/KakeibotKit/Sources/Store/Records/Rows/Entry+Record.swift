import Core
import Foundation
import GRDB

extension Entry {
    static let recurrenceSearchDays = 40

    static func recorded(
        of recurringId: Recurring.ID,
        near scheduled: LocalDate
    ) -> QueryInterfaceRequest<Entry> {
        let earliest = scheduled.adding(days: -recurrenceSearchDays)
        let latest = scheduled.adding(days: recurrenceSearchDays)

        return filter(Column("recurring_id") == recurringId)
            .filter(Column("recurring_date") >= earliest)
            .filter(Column("recurring_date") <= latest)
    }

    static func hasExpense(
        on date: LocalDate,
        in db: Database
    ) throws -> Bool {
        let expenses = filter(Column("date") == date).filter(Column("type") == Kind.expense)
        return try expenses.fetchCount(db) > 0
    }
}

private extension Entry {
    static func date(
        forColumn column: String,
        in row: Row
    ) throws -> Date {
        let text: String = try row.decode(forColumn: column)

        guard let date = Date.stored(text) else {
            let context = DecodingError.Context(
                codingPath: [],
                debugDescription: "\(column): \(text)"
            )

            throw DecodingError.dataCorrupted(context)
        }

        return date
    }
}

extension Entry: StoreRecord {
    public static let databaseTableName = "entry"

    public init(row: Row) throws {
        try self.init(
            id: row.decode(forColumn: "id"),
            type: row.decode(forColumn: "type"),
            amount: row.decode(forColumn: "amount"),
            date: row.decode(forColumn: "date"),
            categoryId: row.decode(forColumn: "category_id"),
            tagId: row.decode(forColumn: "tag_id"),
            templateId: row.decode(forColumn: "template_id"),
            walletId: row.decode(forColumn: "wallet_id"),
            toWalletId: row.decode(forColumn: "to_wallet_id"),
            memo: row.decode(forColumn: "memo"),
            recurringId: row.decode(forColumn: "recurring_id"),
            recurringDate: row.decode(forColumn: "recurring_date"),
            billMonth: row.decode(forColumn: "bill_month"),
            transferId: row.decode(forColumn: "transfer_id"),
            taxIncluded: row.decode(forColumn: "tax_included"),
            refundAmount: row.decode(forColumn: "refund_amount"),
            refundDate: row.decode(forColumn: "refund_date"),
            createdAt: Self.date(forColumn: "created_at", in: row),
            updatedAt: Self.date(forColumn: "updated_at", in: row)
        )
    }
}

extension Entry.Kind: DatabaseValueConvertible {}
