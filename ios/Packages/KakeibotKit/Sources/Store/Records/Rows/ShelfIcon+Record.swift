import Core
import GRDB

extension ShelfIcon: StoreRecord {
    public static let databaseTableName = "shelf_icon"
}

extension ShelfIcon: ArchivableRecord {
    static var notFound: any Error {
        AppDatabase.ShelfIconWriteError.shelfIconNotFound
    }
}

extension ShelfIcon: IconBackedRecord {
    static var iconNotFound: any Error {
        AppDatabase.ShelfIconWriteError.iconNotFound
    }
}

extension ShelfIcon: Archivable {
    public static let ordering = SortableWrite<ShelfIcon>.sortable
    public static let hiding = HidableWrite<ShelfIcon>.hidable
}
