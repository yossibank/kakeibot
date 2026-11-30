import Core
import GRDB

extension EntryTag: StoreRecord {
    public static let databaseTableName = "tag"
}

extension EntryTag: ArchivableRecord {
    static var notFound: any Error {
        AppDatabase.CategoryWriteError.tagNotFound
    }
}

extension EntryTag: Archivable {
    public static let ordering = SortableWrite<EntryTag>.sortable
    public static let hiding = HidableWrite<EntryTag>.hidable
}
