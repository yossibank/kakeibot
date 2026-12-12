import Core

public struct ReviewLastYear {
    public let name: String
    public let note: String
    public let total: Int
    public let previousTotal: Int
    public let rows: [Row]
}

public extension ReviewLastYear {
    struct Row: Identifiable {
        public let id: EntryCategory.ID
        public let name: String
        public let amount: Int
        public let previousAmount: Int
        public let share: ReviewModel.Share?
    }
}

public extension ReviewLastYear {
    var change: Int {
        total - previousTotal
    }

    var largest: Int {
        rows.map { max($0.amount, $0.previousAmount) }.max() ?? 0
    }
}

public extension ReviewLastYear.Row {
    var change: Int {
        amount - previousAmount
    }
}
