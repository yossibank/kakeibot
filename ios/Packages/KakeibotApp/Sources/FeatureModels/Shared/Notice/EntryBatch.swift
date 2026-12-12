import Core

public struct EntryBatch: Hashable, Sendable {
    public let kind: Kind
    public let previous: [Entry]
    public let items: [EntryItem]
    public let refunds: [Adjustment]

    public init(
        kind: Kind,
        previous: [Entry],
        items: [EntryItem] = [],
        refunds: [Adjustment] = []
    ) {
        self.kind = kind
        self.previous = previous
        self.items = items
        self.refunds = refunds
    }
}

public extension EntryBatch {
    enum Kind: Hashable, Sendable {
        case changedCategory
        case changedWallet
        case deleted
    }
}

public extension EntryBatch {
    var message: String {
        let count = "\(previous.count) 件"

        switch kind {
        case .changedCategory: return "\(count)のカテゴリを変えました"
        case .changedWallet: return "\(count)の口座を変えました"
        case .deleted: return "\(count)を削除しました"
        }
    }
}
