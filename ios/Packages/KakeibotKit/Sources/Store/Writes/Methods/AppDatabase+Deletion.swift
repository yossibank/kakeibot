import Core
import Foundation
import GRDB

public extension AppDatabase {
    func restore(
        _ deletion: Deletion,
        at now: Date
    ) async throws {
        try await writer.write { db in
            for record in deletion.records {
                try record.insert(db)
            }

            for entry in deletion.entries where try Entry.exists(db, key: entry.id) {
                try entry.update(db)
            }

            for adjustment in deletion.adjustments {
                try Self.setRefundDate(adjustment.date, by: adjustment, in: db, at: now)
            }

            if let choice = deletion.themeChoice {
                try Self.setSetting(.theme, to: choice, in: db)
            }
        }
    }
}

extension AppDatabase {
    @discardableResult
    static func deleteRecurrings(
        _ recurrings: QueryInterfaceRequest<Recurring>,
        in db: Database,
        at now: Date
    ) throws -> Deletion {
        let deleted = try recurrings.fetchAll(db)
        let ids = deleted.map(\.id)
        let linked = Entry.filter(ids.contains(Column("recurring_id")))
        let entries = try linked.fetchAll(db)
        let updatedAt = now.formatted(.iso8601)

        try linked.updateAll(
            db,
            Column("recurring_id").set(to: nil),
            Column("recurring_date").set(to: nil),
            Column("updated_at").set(to: updatedAt)
        )

        try recurrings.deleteAll(db)

        return Deletion(recurrings: deleted, entries: entries)
    }

    static func detachRewardGoals(
        from entryIDs: [Entry.ID],
        in db: Database,
        at now: Date
    ) throws {
        let updatedAt = now.formatted(.iso8601)

        try RewardGoal
            .filter(entryIDs.contains(Column("entry_id")))
            .updateAll(
                db,
                Column("entry_id").set(to: nil),
                Column("updated_at").set(to: updatedAt)
            )
    }
}
