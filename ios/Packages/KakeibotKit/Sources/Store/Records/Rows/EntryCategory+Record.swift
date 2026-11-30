import Core
import GRDB

extension EntryCategory: StoreRecord {
    public static let databaseTableName = "category"
}

extension EntryCategory.Kind: DatabaseValueConvertible {}

extension EntryCategory: ArchivableRecord {
    static var notFound: any Error {
        AppDatabase.CategoryWriteError.categoryNotFound
    }
}

extension EntryCategory: IconBackedRecord {
    static var iconNotFound: any Error {
        AppDatabase.CategoryWriteError.iconNotFound
    }
}

extension EntryCategory: Archivable {
    public static let ordering = SortableWrite<EntryCategory>.sortable
    public static let hiding = HidableWrite<EntryCategory>.hidable
}
