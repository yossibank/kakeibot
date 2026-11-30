import Core
import Foundation
import GRDB

public extension AppDatabase {
    @discardableResult
    func recordRecurring(
        _ id: Recurring.ID,
        on date: LocalDate,
        at now: Date
    ) async throws -> Entry? {
        try await writer.write { db in
            guard let recurring = try Recurring.fetchOne(db, key: id) else {
                return nil
            }

            let occurrence = recurring.occurrence(on: date)
            var change = CardBillChange()

            let entry = try Self.generateEntry(
                of: recurring,
                on: occurrence,
                change: &change,
                in: db,
                at: now
            )

            try Self.recalculateCardBills(change, in: db, at: now)

            return entry
        }
    }

    func generateRecurringEntries(
        through today: LocalDate,
        at now: Date
    ) async throws {
        try await writer.write { db in
            var change = CardBillChange()

            for recurring in try Recurring.fetchAll(db) {
                try Self.generateEntries(
                    of: recurring,
                    through: today,
                    change: &change,
                    in: db,
                    at: now
                )
            }

            try Self.recalculateCardBills(change, in: db, at: now)
        }
    }
}

extension AppDatabase {
    static func generateEntries(
        of recurring: Recurring,
        through today: LocalDate,
        change: inout CardBillChange,
        in db: Database,
        at now: Date
    ) throws {
        let occurrences = recurring.archivedAt == nil
            ? recurring.pendingOccurrences(through: today)
            : []

        for occurrence in occurrences {
            try generateEntry(of: recurring, on: occurrence, change: &change, in: db, at: now)
        }

        guard recurring.startDate <= today else {
            return
        }

        var updated = recurring

        _ = try updated.updateChanges(db) {
            $0.generatedUntil = today
        }
    }

    static func generateEarlierEntries(
        of recurring: Recurring,
        before previousStart: LocalDate,
        through today: LocalDate,
        change: inout CardBillChange,
        in db: Database,
        at now: Date
    ) throws {
        guard
            recurring.archivedAt == nil,
            recurring.startDate < previousStart
        else {
            return
        }

        let dayBefore = previousStart.adding(days: -1)
        let last = min(dayBefore, today)

        for occurrence in recurring.occurrences(from: recurring.startDate, through: last) {
            try generateEntry(of: recurring, on: occurrence, change: &change, in: db, at: now)
        }
    }

    @discardableResult
    static func generateEntry(
        of recurring: Recurring,
        on occurrence: Recurring.Occurrence,
        change: inout CardBillChange,
        in db: Database,
        at now: Date
    ) throws -> Entry? {
        let entry = try insertEntry(of: recurring, on: occurrence, in: db, at: now)

        if let entry {
            change.after.append(entry)

            if let fee = try fee(of: entry.id, in: db) {
                change.after.append(fee)
            }
        }

        return entry
    }
}
