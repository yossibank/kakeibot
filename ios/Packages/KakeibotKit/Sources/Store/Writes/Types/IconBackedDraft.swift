import Core
import Foundation
import GRDB

protocol IconBackedDraft: Sendable {
    associatedtype Record: IconBackedRecord

    func newIcon(at now: Date) throws -> Icon

    func newRecord(
        iconId: Icon.ID,
        sortOrder: Int,
        at now: Date
    ) throws -> Record

    func applied(
        to icon: Icon,
        at now: Date
    ) throws -> Icon

    func applied(
        to record: Record,
        at now: Date
    ) throws -> Record

    func sortOrder(in db: Database) throws -> Int
    func locked(by record: Record, in db: Database) throws -> Self
}

extension IconBackedDraft {
    func sortOrder(in db: Database) throws -> Int {
        try Record.nextSortOrder(in: db)
    }

    func locked(by record: Record, in db: Database) throws -> Self {
        self
    }
}

extension EntryCategoryDraft: IconBackedDraft {
    func newRecord(
        iconId: Icon.ID,
        sortOrder: Int,
        at now: Date
    ) throws -> EntryCategory {
        try newCategory(iconId: iconId, sortOrder: sortOrder, at: now)
    }

    func sortOrder(in db: Database) throws -> Int {
        let sameKind = EntryCategory
            .filter(Column("kind") == kind.rawValue)
            .filter(Column("wallet_id") == nil)

        return try EntryCategory.nextSortOrder(of: sameKind, in: db)
    }
}

extension IconDraft: IconBackedDraft {
    func newRecord(
        iconId: Icon.ID,
        sortOrder: Int,
        at now: Date
    ) throws -> ShelfIcon {
        ShelfIcon(iconId: iconId, sortOrder: sortOrder, createdAt: now, updatedAt: now)
    }

    func applied(
        to record: ShelfIcon,
        at now: Date
    ) throws -> ShelfIcon {
        var updated = record
        updated.updatedAt = now
        return updated
    }
}

extension RewardRuleDraft: IconBackedDraft {
    func newRecord(
        iconId: Icon.ID,
        sortOrder: Int,
        at now: Date
    ) throws -> RewardRule {
        try newRule(iconId: iconId, sortOrder: sortOrder, at: now)
    }
}

extension WalletDraft: IconBackedDraft {
    func newRecord(
        iconId: Icon.ID,
        sortOrder: Int,
        at now: Date
    ) throws -> Wallet {
        try newWallet(iconId: iconId, sortOrder: sortOrder, at: now)
    }

    func locked(by record: Wallet, in db: Database) throws -> WalletDraft {
        let id = record.id
        let hasRecords = try AppDatabase.hasRecords(of: id, in: db)
        let hasValuations = try AppDatabase.hasValuations(of: id, in: db)
        return locked(by: record, hasRecords: hasRecords, hasValuations: hasValuations)
    }
}
