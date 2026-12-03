public struct CardBill: Hashable, Sendable {
    public let recurring: Recurring
    public let date: LocalDate
    public let amount: Int
    public let balanceBefore: Int
    public let isOpen: Bool

    public init(
        recurring: Recurring,
        date: LocalDate,
        amount: Int,
        balanceBefore: Int,
        isOpen: Bool = false
    ) {
        self.recurring = recurring
        self.date = date
        self.amount = amount
        self.balanceBefore = balanceBefore
        self.isOpen = isOpen
    }
}

public extension CardBill {
    var balanceAfter: Int {
        balanceBefore - amount
    }

    var shortage: Int {
        max(-balanceAfter, 0)
    }

    var period: ClosedRange<LocalDate>? {
        recurring.billingPeriod(paidOn: date)
    }

    var month: YearMonth {
        recurring.occurrenceMonth(of: date)
    }

    static func upcoming(
        recurrings: [Recurring],
        wallets: [Wallet],
        entries: [Entry],
        valuations: [Valuation],
        adjustments: [Adjustment],
        after today: LocalDate,
        count: Int = 1
    ) -> [CardBill] {
        let cardIds = wallets.filter { $0.kind == .card }.map(\.id)
        let cards = Set(cardIds)
        let tomorrow = today.adding(days: 1)
        let plans = Plans(recurrings: recurrings, cards: cards, entries: entries, today: today)
        var paid: [Wallet.ID: Int] = [:]

        return recurrings
            .filter { recurring in
                recurring.type == .transfer
                    && recurring.toWalletId.map(cards.contains) == true
            }
            .flatMap { recurring in
                dates(of: recurring, from: tomorrow, count: count).map { (recurring, $0) }
            }
            .sorted { $0.1 < $1.1 }
            .map { recurring, date in
                let source = recurring.walletId
                let wallet = wallets.first { $0.id == source }

                let recorded = wallet?.balance(
                    with: entries,
                    valuations: valuations,
                    adjustments: adjustments,
                    through: date.adding(days: -1)
                ) ?? 0

                let planned = plans.change(of: source, through: date)
                let before = recorded - paid[source, default: 0] + planned
                let amount = recurring.amount(paidOn: date, entries: entries)
                let closing = recurring.billingPeriod(paidOn: date)?.upperBound
                let isOpen = closing.map { today <= $0 } ?? false

                paid[source, default: 0] += amount

                return CardBill(
                    recurring: recurring,
                    date: date,
                    amount: amount,
                    balanceBefore: before,
                    isOpen: isOpen
                )
            }
    }

    func progress(on today: LocalDate) -> Double {
        guard let period else {
            return 1
        }

        let length = period.lowerBound.days(until: period.upperBound) + 1
        let passed = period.lowerBound.days(until: today) + 1
        let progress = Double(passed) / Double(length)

        return min(max(progress, 0), 1)
    }
}

private extension CardBill {
    static func dates(
        of recurring: Recurring,
        from start: LocalDate,
        count: Int
    ) -> [LocalDate] {
        var dates: [LocalDate] = []
        var cursor = start

        while dates.count < count,
              let next = recurring.nextDate(onOrAfter: cursor) {
            dates.append(next)
            cursor = next.adding(days: 1)
        }

        return dates
    }
}

private struct Plans {
    let recurrings: [Recurring]
    let cards: Set<Wallet.ID>
    let entries: [Entry]
    let today: LocalDate
}

extension Plans {
    func change(
        of source: Wallet.ID,
        through billDate: LocalDate
    ) -> Int {
        let recorded = entries.filter { $0.recurringId != nil }

        return recurrings
            .filter { !isCardBill($0) }
            .flatMap { recurring in
                recurring
                    .occurrences(from: today, through: billDate)
                    .filter { isPlanned($0, of: recurring, in: recorded) }
                    .map { change(of: recurring, on: $0.date, source: source, billDate: billDate) }
            }
            .reduce(0, +)
    }
}

private extension Plans {
    func isCardBill(_ recurring: Recurring) -> Bool {
        recurring.type == .transfer && recurring.toWalletId.map(cards.contains) == true
    }

    func isPlanned(
        _ occurrence: Recurring.Occurrence,
        of recurring: Recurring,
        in recorded: [Entry]
    ) -> Bool {
        guard recurring.record(of: occurrence, in: recorded) == nil else {
            return false
        }

        let isGenerated = recurring.generatedUntil.map { occurrence.date <= $0 } ?? false

        return occurrence.date > today || !isGenerated
    }

    func change(
        of recurring: Recurring,
        on date: LocalDate,
        source: Wallet.ID,
        billDate: LocalDate
    ) -> Int {
        let amount = recurring.amount(paidOn: date, entries: entries)
        let receiver = recurring.type == .income ? recurring.walletId : recurring.toWalletId

        if recurring.type != .income, recurring.walletId == source {
            let fee = recurring.type == .transfer ? recurring.fee ?? 0 : 0
            return -(amount + fee)
        }

        return receiver == source && date < billDate
            ? amount
            : 0
    }
}
