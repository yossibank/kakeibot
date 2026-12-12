import Core
import Foundation
import GRDB

public extension AppDatabase {
    enum RefundWriteError: Error, Equatable {
        case nothingToReceive
    }
}

public extension AppDatabase {
    func refunds(of ids: [Entry.ID]) async throws -> [Adjustment] {
        try await writer.read { db in
            try Self.refunds(of: ids).fetchAll(db)
        }
    }

    @discardableResult
    func receiveRefund(
        of id: Entry.ID,
        to walletId: Wallet.ID,
        on date: LocalDate,
        at now: Date
    ) async throws -> Adjustment {
        try await writer.write { db in
            guard
                var entry = try Entry.fetchOne(db, key: id),
                entry.pendingRefund > 0
            else {
                throw RefundWriteError.nothingToReceive
            }

            entry.refundDate = date
            entry.updatedAt = now
            try entry.update(db)

            let adjustment = Adjustment(
                id: entry.refundAdjustmentId,
                walletId: walletId,
                date: date,
                amount: entry.refundAmount,
                createdAt: now,
                updatedAt: now
            )

            try adjustment.save(db)

            return adjustment
        }
    }
}

extension AppDatabase {
    static func refunds(of ids: [Entry.ID]) -> QueryInterfaceRequest<Adjustment> {
        let refundIds = ids.map { Adjustment.ID($0.uuid) }
        return Adjustment.filter(refundIds.contains(Column("id")))
    }

    static func fitRefund(
        of entry: Entry,
        in db: Database,
        at now: Date
    ) throws {
        guard var adjustment = try Adjustment.fetchOne(db, key: entry.refundAdjustmentId) else {
            return
        }

        guard entry.refundDate != nil else {
            _ = try adjustment.delete(db)
            return
        }

        guard adjustment.amount != entry.refundAmount else {
            return
        }

        adjustment.amount = entry.refundAmount
        adjustment.updatedAt = now
        try adjustment.update(db)
    }

    static func deleteAdjustments(
        _ request: QueryInterfaceRequest<Adjustment>,
        in db: Database,
        at now: Date
    ) throws {
        let adjustments = try request.fetchAll(db)

        _ = try request.deleteAll(db)

        for adjustment in adjustments {
            try setRefundDate(nil, by: adjustment, in: db, at: now)
        }
    }

    static func setRefundDate(
        _ date: LocalDate?,
        by adjustment: Adjustment,
        in db: Database,
        at now: Date
    ) throws {
        guard
            var entry = try Entry.fetchOne(db, key: Entry.ID(adjustment.id.uuid)),
            entry.refundAmount > 0,
            entry.refundDate != date
        else {
            return
        }

        entry.refundDate = date
        entry.updatedAt = now
        try entry.update(db)
    }
}
