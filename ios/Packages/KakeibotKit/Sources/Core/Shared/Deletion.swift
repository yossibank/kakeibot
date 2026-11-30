import Foundation

public struct Deletion: Hashable, Sendable, Identifiable {
    public let id = UUID()

    package var icons: [Icon]
    package var wallets: [Wallet]
    package var categories: [EntryCategory]
    package var tags: [EntryTag]
    package var recurrings: [Recurring]
    package var templates: [EntryTemplate]
    package var budgets: [Budget]
    package var valuations: [Valuation]
    package var adjustments: [Adjustment]
    package var shelfIcons: [ShelfIcon]
    package var rewardRules: [RewardRule]
    package var rewardLogs: [RewardLog]
    package var themes: [Theme]
    package var entries: [Entry]
    package var themeChoice: ThemeChoice?

    package init(
        icons: [Icon] = [],
        wallets: [Wallet] = [],
        categories: [EntryCategory] = [],
        tags: [EntryTag] = [],
        recurrings: [Recurring] = [],
        templates: [EntryTemplate] = [],
        budgets: [Budget] = [],
        valuations: [Valuation] = [],
        adjustments: [Adjustment] = [],
        shelfIcons: [ShelfIcon] = [],
        rewardRules: [RewardRule] = [],
        rewardLogs: [RewardLog] = [],
        themes: [Theme] = [],
        entries: [Entry] = [],
        themeChoice: ThemeChoice? = nil
    ) {
        self.icons = icons
        self.wallets = wallets
        self.categories = categories
        self.tags = tags
        self.recurrings = recurrings
        self.templates = templates
        self.budgets = budgets
        self.valuations = valuations
        self.adjustments = adjustments
        self.shelfIcons = shelfIcons
        self.rewardRules = rewardRules
        self.rewardLogs = rewardLogs
        self.themes = themes
        self.entries = entries
        self.themeChoice = themeChoice
    }
}

public extension Deletion {
    struct Subject: Equatable, Sendable {
        public let kind: Kind
        public let count: Int
        public let names: [String]
    }

    enum Kind: Sendable {
        case wallet
        case category
        case recurring
        case template
        case rewardRule
        case theme
        case shelfIcon
        case valuation
        case adjustment
    }
}

public extension Deletion {
    var subject: Subject? {
        if !wallets.isEmpty {
            return Subject(.wallet, names: wallets.map(\.name))
        }

        if !categories.isEmpty {
            return Subject(.category, names: categories.map(\.name))
        }

        if !recurrings.isEmpty {
            return Subject(.recurring, names: recurrings.map(\.memo))
        }

        if !templates.isEmpty {
            return Subject(.template, names: templates.map(\.name))
        }

        if !rewardRules.isEmpty {
            return Subject(.rewardRule, names: rewardRules.map(\.name))
        }

        if !themes.isEmpty {
            return Subject(.theme, names: themes.map(\.name))
        }

        if !shelfIcons.isEmpty {
            return Subject(.shelfIcon, names: shelfIcons.map { _ in nil })
        }

        if !valuations.isEmpty {
            return Subject(.valuation, names: valuations.map { _ in nil })
        }

        if !adjustments.isEmpty {
            return Subject(.adjustment, names: adjustments.map { _ in nil })
        }

        return nil
    }

    init(merging deletions: [Deletion]) {
        self.init(
            icons: deletions.flatMap(\.icons),
            wallets: deletions.flatMap(\.wallets),
            categories: deletions.flatMap(\.categories),
            tags: deletions.flatMap(\.tags),
            recurrings: deletions.flatMap(\.recurrings),
            templates: deletions.flatMap(\.templates),
            budgets: deletions.flatMap(\.budgets),
            valuations: deletions.flatMap(\.valuations),
            adjustments: deletions.flatMap(\.adjustments),
            shelfIcons: deletions.flatMap(\.shelfIcons),
            rewardRules: deletions.flatMap(\.rewardRules),
            rewardLogs: deletions.flatMap(\.rewardLogs),
            themes: deletions.flatMap(\.themes),
            entries: deletions.flatMap(\.entries),
            themeChoice: deletions.lazy.compactMap(\.themeChoice).first
        )
    }
}

private extension Deletion.Subject {
    init(
        _ kind: Deletion.Kind,
        names: [String?]
    ) {
        self.kind = kind
        self.count = names.count

        self.names = names.compactMap { name in
            name.flatMap { $0.isEmpty ? nil : $0 }
        }
    }
}
