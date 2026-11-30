import Core
import Foundation
import GRDB

public protocol Sortable: Identifiable, Sendable where ID == Identifier<Self> {
    static var ordering: SortableWrite<Self> { get }
}

public struct SortableWrite<Row: Identifiable>: Sendable {
    let reorder: @Sendable ([Row.ID], Database, Date) throws -> Void
}

extension SortableWrite where Row: SortableRecord {
    static var sortable: Self {
        Self { ids, db, now in
            try Row.reorder(ids, in: db, at: now)
        }
    }
}
