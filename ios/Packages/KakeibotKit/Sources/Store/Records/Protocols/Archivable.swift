import Foundation

public protocol Archivable: Hidable {
    var archivedAt: Date? { get }
}
