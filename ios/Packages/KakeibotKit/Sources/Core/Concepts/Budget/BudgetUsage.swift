public struct BudgetUsage: Hashable, Sendable {
    public let baseBudget: Int
    public let carryover: Int
    public let spent: Int
    public let daysLeft: Int

    public init(
        budget: Int,
        carryover: Int = 0,
        spent: Int,
        today: LocalDate,
        periodEnd: LocalDate
    ) {
        let days = periodEnd.dayNumber - today.dayNumber + 1

        self.baseBudget = budget
        self.carryover = carryover
        self.spent = spent
        self.daysLeft = max(days, 1)
    }
}

public extension BudgetUsage {
    var budget: Int {
        baseBudget + carryover
    }

    var remaining: Int {
        budget - spent
    }

    var isOver: Bool {
        spent > budget
    }

    var isNearLimit: Bool {
        budget > 0 && !isOver && spent * 5 >= budget * 4
    }

    var progress: Double {
        guard budget > 0 else {
            return 1
        }

        let ratio = Double(spent) / Double(budget)

        return min(ratio, 1)
    }

    var remainingTitle: String {
        isOver ? "予算オーバー" : "今月あといくら"
    }

    var remainingAmountText: String {
        Yen.text(abs(remaining))
    }

    var remainingText: String {
        if isOver {
            return "オーバー \(Yen.text(-remaining))"
        }

        return "残り \(Yen.text(remaining))"
    }

    var budgetText: String {
        let base = "予算 \(Yen.text(baseBudget))"

        if carryover > 0 {
            return "\(base) ＋ 繰越 \(Yen.text(carryover))"
        }

        if carryover < 0 {
            return "\(base) − 繰越 \(Yen.text(-carryover))"
        }

        return base
    }

    var carryoverText: String {
        let sign = carryover < 0 ? "−" : "＋"
        return "繰越 \(sign)\(Yen.text(abs(carryover)))"
    }

    var warningText: String? {
        isNearLimit ? "予算の 8 割を使いました" : nil
    }
}
