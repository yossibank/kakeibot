import Foundation

public struct Wallet: Hashable, Identifiable, Sendable {
    public let id: ID

    public var name: String
    public var kind: Kind
    public var iconId: Icon.ID
    public var initialBalance: Int
    public var loanAmount: Int?
    public var sortOrder: Int
    public var archivedAt: Date?
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: ID = ID(),
        name: String,
        kind: Kind,
        iconId: Icon.ID,
        initialBalance: Int,
        loanAmount: Int? = nil,
        sortOrder: Int,
        archivedAt: Date? = nil,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.iconId = iconId
        self.initialBalance = initialBalance
        self.loanAmount = loanAmount
        self.sortOrder = sortOrder
        self.archivedAt = archivedAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public extension Wallet {
    typealias ID = Identifier<Wallet>

    enum Kind: String, CaseIterable, Codable, Sendable {
        case cash
        case bank
        case card
        case emoney
        case point
        case other
        case investment
        case loan
    }
}

public extension Wallet {
    static func repaid(
        borrowed: Int,
        balance: Int
    ) -> Int {
        let remaining = max(-balance, 0)
        return min(max(borrowed - remaining, 0), borrowed)
    }

    static func entriesByWallet(_ entries: [Entry]) -> [Wallet.ID: [Entry]] {
        var related: [Wallet.ID: [Entry]] = [:]

        for entry in entries {
            related[entry.walletId, default: []].append(entry)

            if let toWalletId = entry.toWalletId,
               toWalletId != entry.walletId {
                related[toWalletId, default: []].append(entry)
            }
        }

        return related
    }

    func balance(
        with entries: [Entry],
        valuations: [Valuation] = [],
        adjustments: [Adjustment] = [],
        through date: LocalDate? = nil
    ) -> Int {
        let valuation = kind == .investment ? latestValuation(in: valuations, through: date) : nil
        let start = valuation?.amount ?? initialBalance

        let recorded = entries.reduce(start) { balance, entry in
            if let date,
               date < entry.date {
                return balance
            }

            if let valuation,
               valuation.includes(entry) {
                return balance
            }

            return balance + change(by: entry)
        }

        return adjustments.reduce(recorded) { balance, adjustment in
            guard adjustment.walletId == id else {
                return balance
            }

            if let date,
               date < adjustment.date {
                return balance
            }

            if let valuation,
               valuation.includes(adjustment) {
                return balance
            }

            return balance + adjustment.amount
        }
    }
}

extension Wallet {
    func change(by entry: Entry) -> Int {
        switch entry.type {
        case .expense: entry.walletId == id ? -entry.amount : 0
        case .income: entry.walletId == id ? entry.amount : 0
        case .transfer: transferChange(by: entry)
        }
    }
}

private extension Wallet {
    func latestValuation(
        in valuations: [Valuation],
        through date: LocalDate?
    ) -> Valuation? {
        valuations
            .filter { valuation in
                valuation.walletId == id
                    && date.map { valuation.date <= $0 } ?? true
            }
            .max { $0.date < $1.date }
    }

    func transferChange(by entry: Entry) -> Int {
        let outgoing = entry.walletId == id ? -entry.amount : 0
        let incoming = entry.toWalletId == id ? entry.amount : 0
        return outgoing + incoming
    }
}

public extension Wallet.Kind {
    enum Role: CaseIterable, Sendable {
        case onHand
        case card
        case investment
        case loan
    }
}

public extension Wallet.Kind {
    var role: Role {
        switch self {
        case .cash, .bank, .emoney, .point, .other: .onHand
        case .card: .card
        case .investment: .investment
        case .loan: .loan
        }
    }

    var isDebt: Bool {
        self == .card || self == .loan
    }
}

extension Wallet: Codable {
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(kind, forKey: .kind)
        try container.encode(iconId, forKey: .iconId)
        try container.encode(initialBalance, forKey: .initialBalance)
        try container.encodeOrNull(loanAmount, forKey: .loanAmount)
        try container.encode(sortOrder, forKey: .sortOrder)
        try container.encodeOrNull(archivedAt, forKey: .archivedAt)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
    }
}
