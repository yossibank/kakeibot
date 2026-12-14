import Core
import Store

@MainActor
protocol EditHidingInput: AnyObject {
    associatedtype Row: Hidable

    var editingId: Identifier<Row>? { get }
    var isHidden: Bool { get set }
}
