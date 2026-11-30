import Foundation
import GRDB

public protocol Hidable: Sortable {
    static var hiding: HidableWrite<Self> { get }
}

public struct HidableWrite<Row: Identifiable>: Sendable {
    let setHidden: @Sendable (Row.ID, Bool, Database, Date) throws -> Void
}

extension HidableWrite where Row: HidableRecord {
    static var hidable: Self {
        Self { id, isHidden, db, now in
            try Row.setHidden(id, isHidden, in: db, at: now)
        }
    }
}
