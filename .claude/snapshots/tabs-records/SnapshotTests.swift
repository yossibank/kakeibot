import Core
@testable import DesignSystem
@testable import FeatureModels
@testable import Features
import Store
import SwiftUI
import Testing
import UIKit

private let snapshotNow = Date(timeIntervalSince1970: 1_791_774_000)

@MainActor
struct SnapshotTests {
    @Test
    func render() async throws {
        let now = snapshotNow
        let today = LocalDate(now, in: .current)
        let database = try await Self.database(today: today, now: now)
        let model = RecordsModel(
            parts: ScreenParts(database: database, clock: .fixed(snapshotNow)),
            today: today
        )
        let task = Task {
            await model.run()
        }

        try await Self.wait {
            model.input.list != nil && !model.input.recurrings.isEmpty
        }

        for layout in [RecordsLayout.calendar, .list] {
            model.chooseLayout(layout)
            model.state.fields.selectedDate = today

            for variant in Self.variants {
                let view = RecordsView(
                    model: model,
                    onOpenEntry: { _ in },
                    onAddEntry: { _ in },
                    onOpenRecurring: { _ in },
                    onChangeEntries: { _, _ in },
                    onDeleteEntries: { _ in }
                )

                try Self.write(
                    view,
                    variant: variant,
                    title: "記録 › \(layout == .calendar ? "カレンダー" : "一覧")",
                    to: "records-\(layout.rawValue)"
                )
            }
        }

        model.chooseLayout(.calendar)

        let wide = Variant(name: "wide", width: 820, scheme: .light, textSize: .standard)

        try Self.write(
            Self.recordsView(model),
            variant: wide,
            title: "記録 › カレンダー",
            to: "records-calendar"
        )

        model.chooseLayout(.list)

        let selectedDays = model.output.days.prefix(2)
        let firstDayIds = selectedDays.first?.entries.map(\.id) ?? []
        let secondDayIds = selectedDays.dropFirst().first?.entries.prefix(1).map(\.id) ?? []
        let selection = Set(firstDayIds + secondDayIds)

        model.select(selection)

        for variant in Self.variants {
            let view = Self.recordsView(model)

            try Self.write(view, variant: variant, title: "記録 › 選んでいる時", to: "records-selecting")
        }

        model.finishSelecting()

        let deletions = Self.deletions(in: model)

        for (name, change) in deletions {
            for variant in Self.variants {
                let notice = EntryNoticeModel(parts: ScreenParts(
                    database: database,
                    clock: .fixed(snapshotNow)
                ))
                notice.show(change)

                let view = Color.clear
                    .frame(height: 140)
                    .entryNotice(notice, above: 0)

                try Self.write(
                    view,
                    variant: variant,
                    title: "記録 › 消した後 › \(Self.deletionTitle(name))",
                    to: "records-deleted-\(name)"
                )
            }
        }

        model.move(months: -1)

        try await Self.wait {
            !model.output.isCurrentMonth
        }

        for variant in Self.variants {
            let view = RecordsView(
                model: model,
                onOpenEntry: { _ in },
                onAddEntry: { _ in },
                onOpenRecurring: { _ in },
                onChangeEntries: { _, _ in },
                onDeleteEntries: { _ in }
            )

            try Self.write(view, variant: variant, title: "記録 › 前の月", to: "records-previous-month")
        }

        try await Self.writeSearchAndFilter(model, database: database)

        for (name, y) in [("below", 140.0), ("above", 480.0)] {
            for variant in Self.variants {
                let menu = RecordsMarkMenu(
                    anchor: CGRect(x: variant.width - 58, y: y, width: 26, height: 26),
                    onStamp: {},
                    onReward: {},
                    onClose: {}
                )
                .frame(height: 560)
                .background(Palette.background)

                try Self.write(
                    menu,
                    variant: variant,
                    title: "記録 › 印のメニュー › \(name == "below" ? "下に開く" : "上に開く")",
                    to: "records-mark-menu-\(name)"
                )
            }
        }

        task.cancel()

        let entryId = Entry.ID()

        let items = [
            ("牛乳", 2, 396, EntryItem.TaxRate?.some(.reduced)),
            ("食パン", 1, 250, .reduced),
            ("洗剤", 1, 398, .standard),
            ("弁当", 1, 540, nil),
            ("国産大豆の絹ごし豆腐3個パック", 12, 1188, .reduced)
        ]
        .enumerated()
        .map { index, item in
            EntryItem(
                entryId: entryId,
                name: item.0,
                quantity: item.1,
                amount: item.2,
                taxRate: item.3,
                sortOrder: index,
                createdAt: now,
                updatedAt: now
            )
        }

        for theme in [ThemePreset.white, .black, .rose] {
            for variant in Self.variants {
                let receipt = RecordsItemReceipt(items: items, amount: 1674)
                    .padding(24)
                    .background(Palette.background)
                    .environment(\.palette, theme.palette)

                try Self.write(
                    receipt,
                    variant: variant,
                    title: "記録 › レシートの行",
                    note: "テーマ \(Self.themeTitle(theme))",
                    to: "records-item-receipt-\(theme.rawValue)"
                )

                let adjusted = RecordsItemReceipt(items: items, amount: 1600)
                    .padding(24)
                    .background(Palette.background)
                    .environment(\.palette, theme.palette)

                try Self.write(
                    adjusted,
                    variant: variant,
                    title: "記録 › 残高合わせの行",
                    note: "テーマ \(Self.themeTitle(theme))",
                    to: "records-item-adjusted-\(theme.rawValue)"
                )

                let included = RecordsItemReceipt(
                    taxIncluded: true,
                    items: Self.includedItems(entryId: entryId, now: now),
                    amount: 3170
                )
                .padding(24)
                .background(Palette.background)
                .environment(\.palette, theme.palette)

                try Self.write(
                    included,
                    variant: variant,
                    title: "記録 › 含めた行",
                    note: "テーマ \(Self.themeTitle(theme))",
                    to: "records-item-included-\(theme.rawValue)"
                )
            }
        }

        try await Self.writePlanned(today: today, now: now)
    }
}

extension SnapshotTests {
    static func writePlanned(
        today: LocalDate,
        now: Date
    ) async throws {
        let database = try await Self.database(today: today, now: now)
        let probe = RecordsModel(
            parts: ScreenParts(database: database, clock: .fixed(now)),
            today: today
        )
        let probeTask = Task {
            await probe.run()
        }

        try await Self.wait {
            probe.input.list != nil && !probe.input.recurrings.isEmpty
        }

        let planned = probe.output.upcomingDates
        let mixed = try #require(planned.first)
        let plannedOnly = planned.first { $0 != mixed } ?? mixed
        var free = today.adding(days: 1)

        while planned.contains(free) {
            free = free.adding(days: 1)
        }

        probeTask.cancel()

        let options = try await database.entryOptions()
        let wallet = try #require(options.wallets.first)
        let category = try #require(options.expenseCategories.first)

        try await database.saveEntries([
            EntryDraft(
                type: .expense,
                amount: 3200,
                date: mixed,
                categoryId: category.id,
                walletId: wallet.id,
                memo: "歯医者の予約"
            ),
            EntryDraft(
                type: .expense,
                amount: 12800,
                date: free,
                categoryId: category.id,
                walletId: wallet.id,
                memo: "旅行のきっぷ"
            )
        ], at: now)

        let model = RecordsModel(
            parts: ScreenParts(database: database, clock: .fixed(now)),
            today: today
        )
        let task = Task {
            await model.run()
        }

        try await Self.wait {
            model.input.list != nil && !model.input.recurrings.isEmpty && model.output
                .day(on: free) != nil
        }

        for theme in [ThemePreset.white, .black, .rose] {
            let variant = Variant(
                name: theme.rawValue,
                width: 393,
                scheme: theme == .black ? .dark : .light,
                textSize: .standard
            )

            let scenes: [(RecordsLayout, LocalDate, String, String)] = [
                (.list, today, "list", "これからの日が並ぶ一覧"),
                (.calendar, mixed, "calendar-mixed", "記録と予定のある日"),
                (.calendar, plannedOnly, "calendar-only", "予定だけの日"),
                (.calendar, free, "calendar-recorded", "先の日付の記録の日")
            ]

            for (layout, date, name, title) in scenes {
                model.chooseLayout(layout)
                model.state.fields.selectedDate = date

                try Self.write(
                    Self.recordsView(model).environment(\.palette, theme.palette),
                    variant: variant,
                    title: "記録 › \(title)",
                    note: "テーマ \(Self.themeTitle(theme))",
                    to: "records-planned-\(name)"
                )
            }
        }

        task.cancel()
    }
}

extension SnapshotTests {
    struct Variant {
        let name: String
        let width: CGFloat
        let scheme: ColorScheme
        let textSize: ThemeTextSize

        var label: String {
            var parts = ["幅 \(Int(width))", scheme == .dark ? "ダーク" : "ライト"]

            switch textSize {
            case .standard: break
            case .small: parts.append("文字小")
            case .large: parts.append("文字大")
            }

            return parts.joined(separator: "・")
        }
    }
}

private extension SnapshotTests {
    static let directory = "__OUT__"
    static let maxHeight: CGFloat = 2400

    static let variants = [
        Variant(name: "regular", width: 393, scheme: .light, textSize: .standard),
        Variant(name: "narrow", width: 320, scheme: .dark, textSize: .large),
        Variant(name: "pad", width: 954, scheme: .light, textSize: .standard),
        Variant(name: "pad-wide", width: 1126, scheme: .light, textSize: .standard)
    ]

    static func includedItems(
        entryId: Entry.ID,
        now: Date
    ) -> [EntryItem] {
        [("T/O オムレツサンド", 780), ("絹香食パン", 890), ("スイートポテト", 1500)]
            .enumerated()
            .map { index, item in
                EntryItem(
                    entryId: entryId,
                    name: item.0,
                    quantity: 1,
                    amount: item.1,
                    taxRate: .reduced,
                    sortOrder: index,
                    createdAt: now,
                    updatedAt: now
                )
            }
    }

    static func writeSearchAndFilter(
        _ model: RecordsModel,
        database: AppDatabase
    ) async throws {
        let options = try await database.entryOptions()
        let income = try #require(options.incomeCategories.last)

        model.state.fields.isSearching = true
        model.state.fields.searchText = "サブスクの解約金"

        for variant in variants {
            try write(
                recordsView(model),
                variant: variant,
                title: "記録 › 検索 › 見つからない",
                to: "records-search-empty"
            )
        }

        model.state.fields.searchText = "発表会"

        let category = try #require(model.output.searchDays.first?.entries.first?.categoryId)

        model.state.fields.filter = EntryFilter(categoryIds: [income.id])

        for variant in variants {
            try write(
                recordsView(model),
                variant: variant,
                title: "記録 › 検索 › 絞り込み",
                to: "records-search-filtered"
            )
        }

        model.state.fields.filter = EntryFilter(categoryIds: [category])
        model.openCurrentMonth()

        for variant in variants {
            let sheet = RecordsFilterSheet(model: model)
                .frame(height: 720)

            try write(sheet, variant: variant, title: "記録 › 絞り込み", to: "records-filter-sheet")
        }

        model.state.fields.filter = EntryFilter(categoryIds: [income.id])

        for variant in variants {
            let sheet = RecordsFilterSheet(model: model)
                .frame(height: 720)

            try write(
                sheet,
                variant: variant,
                title: "記録 › 絞り込み › なし",
                to: "records-filter-sheet-none"
            )
        }

        model.clearFilter()
    }

    static func recordsView(_ model: RecordsModel) -> RecordsView {
        RecordsView(
            model: model,
            onOpenEntry: { _ in },
            onAddEntry: { _ in },
            onOpenRecurring: { _ in },
            onChangeEntries: { _, _ in },
            onDeleteEntries: { _ in }
        )
    }

    static func deletions(in model: RecordsModel) -> [(String, EntryChange)] {
        guard let list = model.input.list.value else {
            return []
        }

        let entries = model.output.days.flatMap(\.entries)

        let label = { (entry: Entry) in
            EntryChange.label(for: entry) { id in
                list.categories[id]
            } wallet: { id in
                list.wallets[id]
            }
        }

        let long = entries.first { entry in
            !(entry.memo ?? "").isEmpty
        }

        let unnamed = entries.last { entry in
            (entry.memo ?? "").isEmpty
        }

        var short = long
        short?.memo = "ランチ"
        short?.amount = 900

        return [("long", long), ("short", short), ("category", unnamed)]
            .compactMap { name, entry in
                entry.map { entry in
                    (name, EntryChange(kind: .deleted, entry: entry, label: label(entry)))
                }
            }
    }

    static func wait(until isReady: () -> Bool) async throws {
        for _ in 0..<300 where !isReady() {
            try await Task.sleep(for: .milliseconds(10))
        }

        try await Task.sleep(for: .milliseconds(300))
    }

    static func database(
        today: LocalDate,
        now: Date
    ) async throws -> AppDatabase {
        let database = try AppDatabase.inMemory()

        try database.insertDefaultsIfEmpty(at: now)
        try await SettingsMenuSampleData.insert(into: database, today: today, now: now)

        let walletDraft = WalletDraft(
            kind: .bank,
            name: "みずほ銀行 普通預金 給与と生活費の口座",
            mark: .glyph(.bank),
            color: "#4A6FA5",
            initialBalance: 98_765_432
        )

        let categoryDraft = EntryCategoryDraft(
            kind: .expense,
            name: "子どもの習い事と教材と遠征費",
            mark: .glyph(.hobby),
            color: "#E07A5F"
        )

        let ruleDraft = RewardRuleDraft(
            name: "コンビニに寄らずにまっすぐ家に帰れた日",
            amount: 12345,
            icon: IconDraft(mark: .glyph(.food), color: "#E8735A")
        )

        let goalDraft = RewardGoalDraft(
            name: "ずっと欲しかった電動アシスト自転車",
            targetAmount: 1_234_567
        )

        let wallet = try await database.save(walletDraft, at: now)
        let category = try await database.saveCategory(categoryDraft, tags: [], at: now)
        let tagDraft = EntryTagDraft(name: "発表会の衣装と靴")
        let tags = try await database.saveTags([tagDraft], for: category.id, at: now)
        let rule = try await database.save(ruleDraft, at: now)
        let options = try await database.entryOptions()

        _ = try await database.saveRewardGoal(goalDraft, at: now)

        let templateDraft = EntryTemplateDraft(
            name: "子どもの習い事の月謝まとめ払い",
            type: .expense,
            amount: 1_234_567,
            categoryId: category.id,
            tagId: tags.first?.id,
            walletId: wallet.id
        )

        _ = try await database.saveTemplate(templateDraft, at: now)

        let drafts = [
            EntryDraft(
                type: .expense,
                amount: 1_234_567,
                date: today,
                categoryId: category.id,
                tagId: tags.first?.id,
                walletId: wallet.id,
                memo: "発表会の衣装と靴と髪飾りをまとめて買った",
                items: [
                    EntryItem.Draft(name: "発表会の衣装", amount: 1_000_000),
                    EntryItem.Draft(name: "靴", quantity: 2, amount: 200_000, taxRate: .standard),
                    EntryItem.Draft(name: "髪飾り", amount: 34567)
                ]
            ),
            EntryDraft(
                type: .income,
                amount: 12_345_678,
                date: today,
                categoryId: options.incomeCategories.first?.id,
                walletId: wallet.id
            ),
            EntryDraft(
                type: .expense,
                amount: 9_876_543,
                date: today.adding(days: -1),
                categoryId: category.id,
                walletId: wallet.id
            )
        ]

        try await database.saveEntries(drafts, at: now)
        try await database.setReward(rule.id, isAchieved: true, on: today, at: now)

        try await insertRefunds(into: database, today: today, now: now)

        return database
    }

    static func insertRefunds(
        into database: AppDatabase,
        today: LocalDate,
        now: Date
    ) async throws {
        let options = try await database.entryOptions()
        let wallet = try #require(options.wallets.first)

        for (memo, amount, refund, isReceived) in [
            ("飲み会", 20000, 15000, false),
            ("友だちの誕生日プレゼントをみんなの分まとめて", 9800, 7350, false),
            ("映画のチケット", 4000, 2000, true)
        ] {
            let draft = EntryDraft(
                type: .expense,
                amount: amount,
                date: today,
                categoryId: options.expenseCategories.first?.id,
                walletId: wallet.id,
                memo: memo,
                refundAmount: refund
            )

            let entry = try await database.saveEntry(draft, at: now)

            if isReceived {
                try await database.receiveRefund(of: entry.id, to: wallet.id, on: today, at: now)
            }
        }
    }

    static func deletionTitle(_ name: String) -> String {
        switch name {
        case "long": "長いメモ"
        case "short": "短いメモ"
        default: "メモなし"
        }
    }

    static func themeTitle(_ theme: ThemePreset) -> String {
        switch theme {
        case .white: "ホワイト"
        case .black: "ブラック"
        case .rose: "ローズ"
        default: theme.rawValue
        }
    }

    static func write(
        _ view: some View,
        variant: Variant,
        title: String,
        note: String = "",
        to name: String
    ) throws {
        let style = ThemeStyle(
            corner: .standard,
            displayFont: .mincho,
            textFont: .gothic,
            textSize: variant.textSize
        )

        let content = view
            .frame(width: variant.width)
            .frame(maxHeight: maxHeight, alignment: .top)
            .clipped()
            .background(Palette.background)
            .environment(\.themeStyle, style)
            .environment(\.colorScheme, variant.scheme)

        let renderer = ImageRenderer(content: content)

        renderer.scale = 2
        renderer.proposedSize = ProposedViewSize(width: variant.width, height: nil)

        let data = try #require(renderer.uiImage?.pngData())
        let url = URL(fileURLWithPath: directory).appending(path: "\(name)-\(variant.name).png")

        try data.write(to: url)

        try SnapshotIndex.record(
            directory: directory,
            file: "\(name)-\(variant.name).png",
            title: title,
            variant: note.isEmpty ? variant.label : "\(variant.label)・\(note)"
        )
    }
}
