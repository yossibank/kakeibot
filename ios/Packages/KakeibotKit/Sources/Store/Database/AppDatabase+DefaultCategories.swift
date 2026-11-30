import Core
import Foundation
import GRDB

extension AppDatabase {
    struct Seed {
        let name: String
        let glyph: Icon.Glyph
        let color: String
    }
}

extension AppDatabase {
    static let feeSeed = Seed(name: "手数料", glyph: .coin, color: "#A68A64")
    static let transferSeed = Seed(name: "振替", glyph: .banknote, color: "#7A8B99")

    static let expenseCategories: [Seed] = [
        Seed(name: "食費", glyph: .food, color: "#E07A5F"),
        Seed(name: "日用品", glyph: .daily, color: "#81B29A"),
        Seed(name: "交通", glyph: .transit, color: "#3D5A80"),
        Seed(name: "交際", glyph: .social, color: "#F2CC8F"),
        Seed(name: "趣味", glyph: .hobby, color: "#9C6ADE"),
        Seed(name: "衣服", glyph: .clothes, color: "#5FA8D3"),
        Seed(name: "美容", glyph: .beauty, color: "#E5989B"),
        Seed(name: "医療", glyph: .medical, color: "#6CBF84"),
        Seed(name: "住まい", glyph: .home, color: "#B08968"),
        Seed(name: "通信", glyph: .phone, color: "#577590"),
        Seed(name: "光熱費", glyph: .utility, color: "#F4A261"),
        Seed(name: "その他", glyph: .other, color: "#8D99AE")
    ]

    static let incomeCategories: [Seed] = [
        Seed(name: "給料", glyph: .salary, color: "#2A9D8F"),
        Seed(name: "臨時収入", glyph: .bonus, color: "#E9C46A"),
        Seed(name: "その他", glyph: .other, color: "#8D99AE")
    ]

    static func feeCategoryId(
        in db: Database,
        at now: Date
    ) throws -> EntryCategory.ID {
        try categoryId(for: .feeCategory, seed: feeSeed, kind: .expense, in: db, at: now)
    }

    static func transferCategoryId(
        _ kind: EntryCategory.Kind,
        in db: Database,
        at now: Date
    ) throws -> EntryCategory.ID {
        let key: SettingKey<EntryCategory.ID?> = switch kind {
        case .expense: .transferOutCategory
        case .income: .transferInCategory
        }

        return try categoryId(for: key, seed: transferSeed, kind: kind, in: db, at: now)
    }

    static func transferCategoryId(
        _ kind: EntryCategory.Kind,
        ofWallet walletID: Wallet.ID,
        in db: Database,
        at now: Date
    ) throws -> EntryCategory.ID {
        if let id = try existingTransferCategoryId(kind, ofWallet: walletID, in: db) {
            return id
        }

        let icon = try insertIcon(for: transferSeed, into: db, at: now)

        let sameKind = EntryCategory
            .filter(Column("kind") == kind.rawValue)
            .filter(Column("wallet_id") == walletID.description)

        let sortOrder = try EntryCategory.nextSortOrder(of: sameKind, in: db)

        let category = EntryCategory(
            kind: kind,
            name: transferSeed.name,
            iconId: icon.id,
            sortOrder: sortOrder,
            walletId: walletID,
            createdAt: now,
            updatedAt: now
        )

        try category.insert(db)

        return category.id
    }

    static func existingTransferCategoryId(
        _ kind: EntryCategory.Kind,
        ofWallet walletID: Wallet.ID,
        in db: Database
    ) throws -> EntryCategory.ID? {
        let id = try String.fetchOne(
            db,
            sql: """
            SELECT id FROM category
            WHERE wallet_id = ? AND kind = ? AND name = ?
            ORDER BY archived_at IS NOT NULL, sort_order
            LIMIT 1
            """,
            arguments: [walletID.description, kind.rawValue, transferSeed.name]
        )

        return id.flatMap(EntryCategory.ID.init)
    }

    static func categoryId(
        for key: SettingKey<EntryCategory.ID?>,
        seed: Seed,
        kind: EntryCategory.Kind,
        in db: Database,
        at now: Date
    ) throws -> EntryCategory.ID {
        if let id = try setting(key, in: db),
           try EntryCategory.exists(db, key: id) {
            return id
        }

        let icon = try insertIcon(for: seed, into: db, at: now)
        let sameKind = EntryCategory.filter(Column("kind") == kind.rawValue)
        let sortOrder = try EntryCategory.nextSortOrder(of: sameKind, in: db)

        let category = EntryCategory(
            kind: kind,
            name: seed.name,
            iconId: icon.id,
            sortOrder: sortOrder,
            createdAt: now,
            updatedAt: now
        )

        try category.insert(db)
        try setSetting(key, to: category.id, in: db)

        return category.id
    }

    static func insertCategories(
        _ seeds: [Seed],
        kind: EntryCategory.Kind,
        into db: Database,
        at now: Date
    ) throws {
        for (order, seed) in seeds.enumerated() {
            let icon = try insertIcon(for: seed, into: db, at: now)

            let category = EntryCategory(
                kind: kind,
                name: seed.name,
                iconId: icon.id,
                sortOrder: order,
                createdAt: now,
                updatedAt: now
            )

            try category.insert(db)
        }
    }
}
