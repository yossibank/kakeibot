import Core
import GRDB

public extension AppDatabase {
    func categoryListUpdates() -> some AsyncSequence<CategoryList, any Error> {
        ValueObservation.tracking(Self.categoryList).values(in: writer)
    }

    func categoryList() async throws -> CategoryList {
        try await writer.read(Self.categoryList)
    }

    func hasEntries(in categoryId: EntryCategory.ID) async throws -> Bool {
        try await writer.read { db in
            try Self.hasEntries(in: categoryId, db: db)
        }
    }
}

extension AppDatabase {
    static func hasEntries(
        in categoryId: EntryCategory.ID,
        db: Database
    ) throws -> Bool {
        try !Entry.filter(Column("category_id") == categoryId).isEmpty(db)
    }
}

private extension AppDatabase {
    static func categoryList(in db: Database) throws -> CategoryList {
        let categories = try EntryCategory
            .filter(Column("wallet_id") == nil)
            .order(EntryCategory.sortOrder)
            .fetchAll(db)

        let tags = try EntryTag
            .unarchivedInOrder()
            .filter(sql: "category_id IN (SELECT id FROM category WHERE wallet_id IS NULL)")
            .fetchAll(db)

        let pairs = try Icon.fetchAll(db).map { ($0.id, $0) }
        let icons = Dictionary(uniqueKeysWithValues: pairs)

        return CategoryList(categories: categories, tags: tags, icons: icons)
    }
}
