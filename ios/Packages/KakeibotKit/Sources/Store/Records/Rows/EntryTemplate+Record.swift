import Core
import GRDB

extension EntryTemplate: StoreRecord {
    public static let databaseTableName = "template"
}

extension EntryTemplate: ArchivableRecord {
    static var notFound: any Error {
        AppDatabase.TemplateWriteError.templateNotFound
    }
}

extension EntryTemplate: Archivable {
    public static let ordering = SortableWrite<EntryTemplate>.sortable
    public static let hiding = HidableWrite<EntryTemplate>.hidable
}
