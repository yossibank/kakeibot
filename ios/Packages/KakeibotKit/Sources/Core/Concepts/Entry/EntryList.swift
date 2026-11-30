import Foundation

public struct EntryList: Sendable {
    public let days: [EntryDay]
    public let categories: [EntryCategory.ID: EntryCategory]
    public let tags: [EntryTag.ID: EntryTag]
    public let wallets: [Wallet.ID: Wallet]
    public let valuations: [Valuation]
    public let adjustments: [Adjustment]
    public let icons: [Icon.ID: Icon]
    public let cardBills: [Recurring]
    public let items: [Entry.ID: [EntryItem]]
    public let sharedWalletIds: Set<Wallet.ID>
    public let entries: [Entry]
    public let entriesByWallet: [Wallet.ID: [Entry]]

    public init(
        days: [EntryDay],
        categories: [EntryCategory.ID: EntryCategory],
        tags: [EntryTag.ID: EntryTag],
        wallets: [Wallet.ID: Wallet],
        valuations: [Valuation] = [],
        adjustments: [Adjustment] = [],
        icons: [Icon.ID: Icon],
        cardBills: [Recurring] = [],
        items: [Entry.ID: [EntryItem]] = [:],
        sharedWalletIds: Set<Wallet.ID> = []
    ) {
        self.days = days
        self.categories = categories
        self.tags = tags
        self.wallets = wallets
        self.valuations = valuations
        self.adjustments = adjustments
        self.icons = icons
        self.cardBills = cardBills
        self.items = items
        self.sharedWalletIds = sharedWalletIds
        self.entries = days.flatMap(\.entries)
        self.entriesByWallet = Wallet.entriesByWallet(entries)
    }
}

public extension EntryList {
    func isShared(_ wallet: Wallet) -> Bool {
        sharedWalletIds.contains(wallet.id)
    }

    func balance(
        of wallet: Wallet,
        through date: LocalDate? = nil
    ) -> Int {
        wallet.balance(
            with: entriesByWallet[wallet.id] ?? [],
            valuations: valuations,
            adjustments: adjustments,
            through: date
        )
    }

    func budgetCarryover(
        budgets: [Budget],
        from start: YearMonth?,
        into month: YearMonth,
        startingOn startDay: MonthStartDay
    ) -> Int {
        budgets.carryover(into: month, from: start) { month in
            let period = month.period(startingOn: startDay)
            return days.within(period).expenseTotal
        }
    }

    func title(of entry: Entry) -> String {
        if let category = entry.categoryId.flatMap({ categories[$0] }) {
            return category.name
        }

        switch entry.type {
        case .transfer: return "振替"
        case .expense, .income: return "未分類"
        }
    }

    func title(of recurring: Recurring) -> String? {
        let category = recurring.categoryId.flatMap { categories[$0] }
        return recurring.title(categoryName: category?.name)
    }

    func place(of recurring: Recurring) -> String? {
        let wallet = wallets[recurring.walletId]

        guard recurring.type == .transfer else {
            return wallet?.name
        }

        let destination = recurring.toWalletId.flatMap { wallets[$0] }

        return [wallet?.name, destination?.name].compactMap(\.self).joined(separator: " → ")
    }

    func amount(
        of recurring: Recurring,
        on date: LocalDate
    ) -> Int {
        recurring.amount(paidOn: date, entries: entries)
    }

    func upcomingCardBills(
        recurrings: [Recurring],
        after date: LocalDate,
        count: Int = 1
    ) -> [CardBill] {
        CardBill.upcoming(
            recurrings: recurrings,
            wallets: Array(wallets.values),
            entries: entries,
            valuations: valuations,
            adjustments: adjustments,
            after: date,
            count: count
        )
    }

    func icon(of recurring: Recurring) -> Icon? {
        let category = recurring.categoryId.flatMap { categories[$0] }

        let iconId = recurring.type == .transfer
            ? wallets[recurring.walletId]?.iconId
            : category?.iconId

        return iconId.flatMap { icons[$0] }
    }

    func icon(for template: EntryTemplate) -> Icon? {
        let category = categories[template.categoryId]
        return category.flatMap { icons[$0.iconId] }
    }

    func detailParts(for template: EntryTemplate) -> [String?] {
        let category = categories[template.categoryId]?.name
        let shown = template.tagId.flatMap { tags[$0] }.flatMap { $0.archivedAt == nil ? $0 : nil }
        let tag = shown?.name
        let wallet = wallets[template.walletId]?.name
        return [category, tag, wallet]
    }

    func ordered(
        _ templates: [EntryTemplate],
        by order: TemplateOrder,
        today: LocalDate
    ) -> [EntryTemplate] {
        let uses = order == .frequent ? templateUses(through: today) : [:]

        return templates.sorted { lhs, rhs in
            isOrdered(lhs, rhs, by: order, uses: uses)
        }
    }
}

private extension EntryList {
    static let japanese = Locale(identifier: "ja_JP")

    func templateUses(through today: LocalDate) -> [EntryTemplate.ID: Int] {
        let start = today.adding(days: 1 - TemplateOrder.frequentDays)
        var uses: [EntryTemplate.ID: Int] = [:]

        for day in days where day.date >= start && day.date <= today {
            for case let id? in day.entries.map(\.templateId) {
                uses[id, default: 0] += 1
            }
        }

        return uses
    }

    func categoryOrder(of template: EntryTemplate) -> Int {
        categories[template.categoryId]?.sortOrder ?? .max
    }

    func isOrdered(
        _ lhs: EntryTemplate,
        _ rhs: EntryTemplate,
        by order: TemplateOrder,
        uses: [EntryTemplate.ID: Int]
    ) -> Bool {
        switch order {
        case .manual:
            break

        case .frequent:
            let left = uses[lhs.id, default: 0]
            let right = uses[rhs.id, default: 0]

            if left != right {
                return left > right
            }

        case .category:
            let left = categoryOrder(of: lhs)
            let right = categoryOrder(of: rhs)

            if left != right {
                return left < right
            }

        case .amount:
            let left = lhs.amount ?? -1
            let right = rhs.amount ?? -1

            if left != right {
                return left > right
            }

        case .name:
            let result = lhs.name.compare(
                rhs.name,
                options: [.caseInsensitive, .numeric, .widthInsensitive],
                locale: Self.japanese
            )

            if result != .orderedSame {
                return result == .orderedAscending
            }
        }

        return lhs.sortOrder < rhs.sortOrder
    }
}

extension EntryList: Equatable {
    public static func == (
        lhs: EntryList,
        rhs: EntryList
    ) -> Bool {
        lhs.days == rhs.days
            && lhs.categories == rhs.categories
            && lhs.tags == rhs.tags
            && lhs.wallets == rhs.wallets
            && lhs.valuations == rhs.valuations
            && lhs.adjustments == rhs.adjustments
            && lhs.icons == rhs.icons
            && lhs.cardBills == rhs.cardBills
            && lhs.items == rhs.items
            && lhs.sharedWalletIds == rhs.sharedWalletIds
    }
}
