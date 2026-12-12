import Foundation

public struct ReviewGoal: Hashable, Identifiable, Sendable {
    public let id: ID
    public let period: String

    public var kind: Kind
    public var categoryId: EntryCategory.ID?
    public var memo: String?
    public var baseline: Int
    public var target: Int
    public var saving: Int
    public var result: Int?
    public var saved: Int?
    public var createdAt: Date
    public var checkedAt: Date?

    public init(
        id: ID = ID(),
        period: String,
        kind: Kind,
        categoryId: EntryCategory.ID?,
        memo: String? = nil,
        baseline: Int,
        target: Int,
        saving: Int,
        result: Int? = nil,
        saved: Int? = nil,
        createdAt: Date,
        checkedAt: Date? = nil
    ) {
        self.id = id
        self.period = period
        self.kind = kind
        self.categoryId = categoryId
        self.memo = memo
        self.baseline = baseline
        self.target = target
        self.saving = saving
        self.result = result
        self.saved = saved
        self.createdAt = createdAt
        self.checkedAt = checkedAt
    }
}

public extension ReviewGoal {
    typealias ID = Identifier<ReviewGoal>

    enum Kind: String, Codable, Hashable, Sendable {
        case count
        case average
    }

    struct Progress: Hashable, Sendable {
        public let count: Int
        public let amount: Int
        public let projectedCount: Int
        public let elapsedRatio: Double

        public init(
            count: Int,
            amount: Int,
            projectedCount: Int,
            elapsedRatio: Double
        ) {
            self.count = count
            self.amount = amount
            self.projectedCount = projectedCount
            self.elapsedRatio = elapsedRatio
        }
    }

    enum Status: Hashable, Sendable {
        case within
        case likelyOver
        case over
    }
}

public extension ReviewGoal {
    var isAchieved: Bool? {
        result.map { $0 <= target }
    }

    func progress(
        of entries: [Entry],
        in range: ClosedRange<LocalDate>,
        today: LocalDate
    ) -> Progress {
        let memo = Self.normalizedMemo(memo)

        let matched = entries.filter { entry in
            entry.type == .expense
                && range.contains(entry.date)
                && entry.date <= today
                && entry.categoryId == categoryId
                && (memo == nil || Self.normalizedMemo(entry.memo) == memo)
        }

        let pace = ReviewPace(
            limit: target,
            basis: .budget,
            spent: matched.count,
            range: range,
            today: today
        )

        return Progress(
            count: matched.count,
            amount: matched.reduce(0) { $0 + $1.ownAmount },
            projectedCount: pace.projected,
            elapsedRatio: pace.elapsedRatio
        )
    }

    func current(of progress: Progress) -> Int {
        switch kind {
        case .count:
            progress.count

        case .average:
            progress.count > 0 ? progress.amount / progress.count : 0
        }
    }

    func status(of progress: Progress) -> Status? {
        let isOver = kind == .count
            && progress.count > target

        let isWithin = switch kind {
        case .count: progress.projectedCount <= target
        case .average: current(of: progress) <= target
        }

        if isOver {
            return .over
        }

        if isWithin {
            return .within
        }

        return progress.elapsedRatio < Self.settledRatio ? nil : .likelyOver
    }
}

private extension ReviewGoal {
    static let settledRatio = 0.3
}

extension ReviewGoal: Codable {
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(id, forKey: .id)
        try container.encode(period, forKey: .period)
        try container.encode(kind, forKey: .kind)
        try container.encodeOrNull(categoryId, forKey: .categoryId)
        try container.encodeOrNull(memo, forKey: .memo)
        try container.encode(baseline, forKey: .baseline)
        try container.encode(target, forKey: .target)
        try container.encode(saving, forKey: .saving)
        try container.encodeOrNull(result, forKey: .result)
        try container.encodeOrNull(saved, forKey: .saved)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encodeOrNull(checkedAt, forKey: .checkedAt)
    }
}
