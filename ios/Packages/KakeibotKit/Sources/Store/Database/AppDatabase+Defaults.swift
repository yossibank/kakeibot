import Core
import Foundation
import GRDB

public extension AppDatabase {
    func insertDefaultsIfEmpty(at now: Date) throws {
        try writer.write { db in
            guard
                try !Self.isAwaitingFirstFetch(in: db),
                try Wallet.fetchCount(db) == 0,
                try EntryCategory.filter(Column("wallet_id") == nil).fetchCount(db) == 0
            else {
                return
            }

            try Self.insertDefaults(into: db, at: now)
        }
    }

    func insertShelfIfEmpty(at now: Date) throws {
        try writer.write { db in
            guard
                try !Self.isAwaitingFirstFetch(in: db),
                try ShelfIcon.fetchCount(db) == 0
            else {
                return
            }

            try Self.insertShelf(into: db, at: now)
        }
    }

    func insertTemplatesIfEmpty(at now: Date) async throws {
        try await writer.write { db in
            guard try EntryTemplate.fetchCount(db) == 0 else {
                return
            }

            try Self.insertTemplates(into: db, at: now)
        }
    }
}

extension AppDatabase {
    static func insertIcon(
        for seed: Seed,
        into db: Database,
        at now: Date
    ) throws -> Icon {
        try insertIcon(glyph: seed.glyph, color: seed.color, into: db, at: now)
    }

    static func insertIcon(
        glyph: Icon.Glyph,
        color: String,
        into db: Database,
        at now: Date
    ) throws -> Icon {
        let icon = Icon(
            emoji: nil,
            text: nil,
            glyph: glyph,
            color: color,
            createdAt: now,
            updatedAt: now
        )

        try icon.insert(db)

        return icon
    }
}

private extension AppDatabase {
    static let wallets: [(Seed, Wallet.Kind)] = [
        (Seed(name: "財布", glyph: .cash, color: "#C9A465"), .cash),
        (Seed(name: "銀行", glyph: .bank, color: "#4A6FA5"), .bank)
    ]

    static let templates: [(name: String, category: String)] = [
        ("コンビニ", "食費"),
        ("ランチ", "食費"),
        ("電車", "交通"),
        ("日用品", "日用品")
    ]

    static let shelf: [(Icon.Glyph, String)] = [
        (.star, "#C9A465"),
        (.party, "#E07A5F"),
        (.trophy, "#E9C46A"),
        (.cake, "#E5989B"),
        (.fitness, "#6CBF84"),
        (.travel, "#5FA8D3"),
        (.sun, "#F4A261"),
        (.moon, "#577590")
    ]

    static func isAwaitingFirstFetch(in db: Database) throws -> Bool {
        try Bool.fetchOne(
            db,
            sql: "SELECT enabled AND engine_state IS NULL FROM sync_state"
        ) ?? false
    }

    static func insertDefaults(
        into db: Database,
        at now: Date
    ) throws {
        for (order, (seed, kind)) in wallets.enumerated() {
            let icon = try insertIcon(for: seed, into: db, at: now)

            let wallet = Wallet(
                name: seed.name,
                kind: kind,
                iconId: icon.id,
                initialBalance: 0,
                sortOrder: order,
                createdAt: now,
                updatedAt: now
            )

            try wallet.insert(db)
        }

        try insertCategories(expenseCategories, kind: .expense, into: db, at: now)
        try insertCategories(incomeCategories, kind: .income, into: db, at: now)
    }

    static func insertTemplates(
        into db: Database,
        at now: Date
    ) throws {
        let wallets = try Wallet.fetchAll(db)
            .filter { $0.archivedAt == nil }
            .sorted { $0.sortOrder < $1.sortOrder }

        let wallet = wallets.first { $0.kind == .cash } ?? wallets.first

        guard let wallet else {
            return
        }

        let categories = try EntryCategory.filter(Column("wallet_id") == nil).fetchAll(db)
            .filter { $0.kind == .expense && $0.archivedAt == nil }

        let seeds = templates.compactMap { seed in
            categories.first { $0.name == seed.category }.map { (seed.name, $0) }
        }

        for (order, (name, category)) in seeds.enumerated() {
            let template = EntryTemplate(
                name: name,
                type: .expense,
                amount: nil,
                categoryId: category.id,
                walletId: wallet.id,
                sortOrder: order,
                createdAt: now,
                updatedAt: now
            )

            try template.insert(db)
        }
    }

    static func insertShelf(
        into db: Database,
        at now: Date
    ) throws {
        for (order, (glyph, color)) in shelf.enumerated() {
            let icon = try insertIcon(glyph: glyph, color: color, into: db, at: now)

            let shelfIcon = ShelfIcon(
                iconId: icon.id,
                sortOrder: order,
                createdAt: now,
                updatedAt: now
            )

            try shelfIcon.insert(db)
        }
    }
}
