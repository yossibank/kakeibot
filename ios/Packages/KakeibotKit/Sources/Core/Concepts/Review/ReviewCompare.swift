import Foundation

public struct ReviewCompare: Hashable, Sendable {
    public let rows: [Row]
    public let special: Entry?
    public let periods: Int

    public init(
        entries: [Entry],
        in range: ClosedRange<LocalDate>,
        history: [ClosedRange<LocalDate>]
    ) {
        let expenses = entries.filter { $0.type == .expense && $0.categoryId != nil }
        let current = expenses.filter { range.contains($0.date) }

        let recorded = history.filter { past in
            expenses.contains { past.contains($0.date) }
        }

        var sums: [EntryCategory.ID: Int] = [:]

        for entry in expenses where recorded.contains(where: { $0.contains(entry.date) }) {
            if let categoryId = entry.categoryId {
                sums[categoryId, default: 0] += entry.ownAmount
            }
        }

        let averages = recorded.isEmpty ? [:] : sums.mapValues { $0 / recorded.count }
        let special = Self.special(in: current, averages: averages)

        var totals: [EntryCategory.ID: Int] = [:]

        for entry in current where entry.id != special?.id {
            if let categoryId = entry.categoryId {
                totals[categoryId, default: 0] += entry.ownAmount
            }
        }

        let categories = Set(totals.keys).union(averages.keys)

        self.periods = recorded.count
        self.special = special

        self.rows = recorded.isEmpty
            ? []
            : categories
                .map { id in
                    Row(
                        categoryId: id,
                        amount: totals[id, default: 0],
                        average: averages[id, default: 0]
                    )
                }
                .sorted { abs($0.difference) > abs($1.difference) }
    }
}

public extension ReviewCompare {
    struct Row: Hashable, Sendable {
        public let categoryId: EntryCategory.ID
        public let amount: Int
        public let average: Int

        public init(
            categoryId: EntryCategory.ID,
            amount: Int,
            average: Int
        ) {
            self.categoryId = categoryId
            self.amount = amount
            self.average = average
        }
    }

    enum Tone: Hashable, Sendable {
        case more
        case less
        case usual
    }

    struct Why: Hashable, Sendable {
        public let parts: [Part]
        public let memo: String?

        public init(
            parts: [Part],
            memo: String?
        ) {
            self.parts = parts
            self.memo = memo
        }
    }
}

public extension ReviewCompare {
    static let specialMinimum = 10000
    static let usualMinimum = 500

    static func tone(
        amount: Int,
        average: Int
    ) -> Tone {
        let difference = amount - average
        let margin = max(average / 10, usualMinimum)

        if abs(difference) <= margin {
            return .usual
        }

        return difference > 0 ? .more : .less
    }

    static func why(
        entries: [Entry],
        categoryId: EntryCategory.ID,
        in range: ClosedRange<LocalDate>,
        history: [ClosedRange<LocalDate>]
    ) -> Why? {
        let expenses = entries.filter { entry in
            entry.type == .expense && entry.categoryId == categoryId
        }

        let recorded = history.filter { past in
            entries.contains { $0.type == .expense && past.contains($0.date) }
        }

        let current = expenses.filter { range.contains($0.date) }
        let pastCount = expenses.count { entry in recorded.contains { $0.contains(entry.date) } }
        let usualCount = pastCount / max(recorded.count, 1)
        let top = topMemo(current)
        let memo = top.map(memoParts)
        let weekend = weekendParts(current)

        let parts: [Why.Part] = switch (memo, weekend) {
        case let (memo?, weekend?): memo + [.text(" 件あり、")] + weekend + [.text("でした。")]
        case let (memo?, nil): memo + [.text(" 件ありました。")]
        case let (nil, weekend?): weekend + [.text("でした。")]
        case (nil, nil): countParts(current, usual: usualCount)
        }

        return Why(parts: parts, memo: top?.name)
    }
}

private extension ReviewCompare {
    static func special(
        in entries: [Entry],
        averages: [EntryCategory.ID: Int]
    ) -> Entry? {
        entries
            .filter { entry in
                let average = entry.categoryId.flatMap { averages[$0] } ?? 0
                return entry.ownAmount >= specialMinimum && entry.ownAmount >= average * 2
            }
            .max { $0.ownAmount < $1.ownAmount }
    }

    static func topMemo(_ entries: [Entry]) -> (name: String, count: Int)? {
        let memos = entries.compactMap { ReviewGoal.normalizedMemo($0.memo) }
        let counts = Dictionary(memos.map { ($0, 1) }, uniquingKeysWith: +)

        let top = counts.max { lhs, rhs in
            lhs.value == rhs.value ? lhs.key > rhs.key : lhs.value < rhs.value
        }

        guard
            let top,
            top.value >= ReviewGoal.memoMinimum
        else {
            return nil
        }

        return (top.key, top.value)
    }

    static func memoParts(_ top: (name: String, count: Int)) -> [Why.Part] {
        [.text("「\(top.name)」の記録が "), .number("\(top.count)")]
    }

    static func weekendParts(_ entries: [Entry]) -> [Why.Part]? {
        let weekend = entries.count { [.saturday, .sunday].contains($0.date.weekday) }

        let leans = entries.count >= 3
            && weekend * 2 > entries.count

        guard leans else {
            return nil
        }

        return [
            .number("\(entries.count)"),
            .text(" 件のうち "),
            .number("\(weekend)"),
            .text(" 件が土日")
        ]
    }

    static func countParts(
        _ entries: [Entry],
        usual: Int
    ) -> [Why.Part] {
        let total = entries.reduce(0) { $0 + $1.ownAmount }
        let largest = entries.map(\.ownAmount).max() ?? 0

        if entries.count > usual {
            return [
                .text("記録が "),
                .number("\(entries.count)"),
                .text(" 件で、いつもの "),
                .number("\(usual)"),
                .text(" 件より多めでした。")
            ]
        }

        if entries.count >= 2,
           largest * 2 >= total {
            return [
                .number(Yen.text(largest)),
                .text(" の記録が "),
                .number("1"),
                .text(" 件ありました。")
            ]
        }

        return [.text("1 回あたりの額が、いつもより高めでした。")]
    }
}

public extension ReviewCompare.Row {
    var difference: Int {
        amount - average
    }

    var tone: ReviewCompare.Tone {
        ReviewCompare.tone(amount: amount, average: average)
    }
}

public extension ReviewCompare.Why {
    enum Part: Hashable, Sendable {
        case text(String)
        case number(String)
    }
}

public extension ReviewCompare.Why {
    var text: String {
        parts.map { part in
            switch part {
            case let .text(text), let .number(text): text
            }
        }
        .joined()
    }
}
