@testable import AppWidget
import Core
import DesignSystem
import SwiftUI
import Testing
import UIKit
import WidgetKit

private let snapshotNow = Date(timeIntervalSince1970: 1_791_774_000)

@MainActor
struct SnapshotTests {
    @Test
    func render() throws {
        let today = LocalDate(snapshotNow, in: .current)

        for (name, title, summary) in Self.cases(on: today) {
            let entry = BudgetWidgetEntry(
                date: snapshotNow,
                summary: summary,
                look: .followsDevice,
                style: .standard
            )

            for shape in Self.shapes {
                let view = shape.view(entry)
                    .frame(width: shape.size.width, height: shape.size.height)
                    .background(shape.background)

                try Self.write(
                    view,
                    title: "ウィジェット › あといくら › \(title)",
                    variant: shape.label,
                    to: "\(name)-\(shape.name).png"
                )
            }
        }

        for (name, title, summary) in Self.quickCases() {
            let entry = QuickRecordWidgetEntry(
                date: snapshotNow,
                summary: summary,
                look: .followsDevice,
                style: .standard
            )

            for (shape, size) in Self.quickShapes {
                let view = QuickRecordWidgetView(entry: entry, family: shape)
                    .frame(width: size.width, height: size.height)
                    .background(Color(white: 0.97))

                let width = Int(size.width)
                let height = Int(size.height)
                let fileName = "quick-\(name)-\(width)x\(height).png"

                try Self.write(
                    view,
                    title: "ウィジェット › すぐ記録 › \(title)",
                    variant: "\(shape == .systemMedium ? "中" : "大") \(width)×\(height)",
                    to: fileName
                )
            }
        }

        try Self.renderCalendars()
    }
}

extension SnapshotTests {
    struct Shape {
        let name: String
        let label: String
        let size: CGSize
        let background: Color
        let view: (BudgetWidgetEntry) -> AnyView
    }
}

private extension SnapshotTests {
    static let directory = "__OUT__"

    static let shapes: [Shape] = [
        home("small", "小", .systemSmall, CGSize(width: 170, height: 170)),
        home("medium", "中", .systemMedium, CGSize(width: 364, height: 170)),
        lock("circular", "ロック画面・円形", .accessoryCircular, CGSize(width: 76, height: 76)),
        lock("rectangular", "ロック画面・長方形", .accessoryRectangular, CGSize(width: 172, height: 76)),
        lock("inline", "ロック画面・1 行", .accessoryInline, CGSize(width: 260, height: 24))
    ]

    static let quickShapes: [(WidgetFamily, CGSize)] = [
        (.systemMedium, CGSize(width: 364, height: 170)),
        (.systemLarge, CGSize(width: 364, height: 382)),
        (.systemMedium, CGSize(width: 329, height: 155)),
        (.systemLarge, CGSize(width: 329, height: 345)),
        (.systemMedium, CGSize(width: 321, height: 148)),
        (.systemLarge, CGSize(width: 321, height: 324))
    ]

    static let calendarShapes: [(WidgetFamily, CGSize)] = [
        (.systemSmall, CGSize(width: 170, height: 170)),
        (.systemMedium, CGSize(width: 364, height: 170)),
        (.systemLarge, CGSize(width: 364, height: 382)),
        (.systemSmall, CGSize(width: 148, height: 148)),
        (.systemMedium, CGSize(width: 321, height: 148)),
        (.systemLarge, CGSize(width: 321, height: 324))
    ]

    static func renderCalendars() throws {
        let today = LocalDate(snapshotNow, in: .current)
        let longMonth = try #require(LocalDate("2026-08-30"))
        let sample = CalendarWidgetSummary.sample(on: today)

        let huge = CalendarWidgetSummary(
            month: 10,
            today: today,
            monthExpense: 12_345_678,
            usage: nil,
            weekdays: sample.weekdays,
            weeks: sample.weeks,
            expenses: sample.expenses.mapValues { $0 * 1000 }
        )

        let cases: [(String, String, CalendarWidgetSummary?, Bool, ColorScheme)] = [
            ("normal", "通常", sample, true, .light),
            ("dark", "ダーク", sample, true, .dark),
            ("locked", "Pro なし", sample, false, .light),
            ("sixweeks", "6 週の月", .sample(on: longMonth), true, .light),
            ("huge", "大きな金額・予算なし", huge, true, .light),
            ("empty", "空", nil, false, .light)
        ]

        for (name, title, summary, isUnlocked, scheme) in cases {
            let entry = CalendarWidgetEntry(
                date: snapshotNow,
                summary: summary,
                isUnlocked: isUnlocked,
                look: .followsDevice,
                style: .standard
            )

            for (family, size) in calendarShapes {
                let width = Int(size.width)
                let height = Int(size.height)

                let view = CalendarWidgetView(entry: entry, family: family)
                    .frame(width: size.width, height: size.height)
                    .background(Color(white: scheme == .dark ? 0.1 : 0.97))
                    .environment(\.colorScheme, scheme)

                try write(
                    view,
                    title: "ウィジェット › カレンダー › \(title)",
                    variant: "\(width)×\(height)",
                    to: "calendar-\(name)-\(width)x\(height).png"
                )
            }
        }
    }

    static func quickCases() -> [(String, String, QuickRecordWidgetSummary)] {
        let sample = QuickRecordWidgetSummary.sample()
        let until = snapshotNow.addingTimeInterval(60)

        let recorded = QuickRecordWidgetSummary.Recorded(
            id: Entry.ID(),
            name: "ランチ",
            amount: 980,
            until: until
        )

        let undo = QuickRecordWidgetSummary(
            todayExpense: sample.todayExpense,
            tiles: sample.tiles,
            todayRecords: sample.todayRecords,
            todayCount: sample.todayCount,
            recorded: recorded
        )

        let longTiles = sample.tiles.map { tile in
            QuickRecordWidgetSummary.Tile(
                id: tile.id,
                name: "子どもの習い事の月謝まとめ払い",
                detail: "子どもの習い事・みずほ銀行",
                shortDetail: "子どもの習い事",
                amount: tile.amount.map { $0 * 10000 },
                icon: tile.icon
            )
        }

        let longRecords = sample.todayRecords.map { record in
            QuickRecordWidgetSummary.Record(
                id: record.id,
                title: "子どもの習い事と教材と遠征費",
                detail: "発表会の衣装と靴・みずほ銀行",
                amount: record.amount * 10000,
                type: record.type,
                icon: record.icon
            )
        }

        let wideTiles = sample.tiles.enumerated().map { index, tile in
            QuickRecordWidgetSummary.Tile(
                id: tile.id,
                name: index.isMultiple(of: 2) ? "大阪ガス" : tile.name,
                detail: index.isMultiple(of: 2) ? "水道光熱費・楽天カード" : tile.detail,
                shortDetail: index.isMultiple(of: 2) ? "水道光熱費" : tile.shortDetail,
                amount: tile.amount,
                icon: tile.icon
            )
        }

        let wide = QuickRecordWidgetSummary(
            todayExpense: sample.todayExpense,
            tiles: wideTiles,
            todayRecords: sample.todayRecords,
            todayCount: sample.todayCount,
            recorded: nil
        )

        let long = QuickRecordWidgetSummary(
            todayExpense: 12_345_678,
            tiles: longTiles,
            todayRecords: longRecords,
            todayCount: sample.todayCount,
            recorded: nil
        )

        let two = QuickRecordWidgetSummary(
            todayExpense: sample.todayExpense,
            tiles: Array(sample.tiles.prefix(2)),
            todayRecords: sample.todayRecords,
            todayCount: sample.todayCount,
            recorded: nil
        )

        let zero = QuickRecordWidgetSummary(
            todayExpense: 0,
            tiles: sample.tiles,
            todayRecords: [],
            todayCount: 0,
            recorded: nil
        )

        let one = QuickRecordWidgetSummary(
            todayExpense: sample.todayExpense,
            tiles: sample.tiles,
            todayRecords: Array(sample.todayRecords.prefix(1)),
            todayCount: 1,
            recorded: nil
        )

        let none = QuickRecordWidgetSummary(
            todayExpense: 0,
            tiles: [],
            todayRecords: [],
            todayCount: 0,
            recorded: nil
        )

        return [
            ("normal", "通常", sample),
            ("undo", "取り消し", undo),
            ("wide", "項目の長さが混在", wide),
            ("long", "長い名前と大きな金額", long),
            ("two", "項目 2 件", two),
            ("zero", "今日の記録なし", zero),
            ("one", "今日の記録 1 件", one),
            ("none", "項目なし", none)
        ]
    }

    static func cases(on today: LocalDate) -> [(String, String, BudgetWidgetSummary?)] {
        let periodEnd = today.adding(days: 8)

        let over = BudgetUsage(
            budget: 90000,
            spent: 93000,
            today: today,
            periodEnd: periodEnd
        )

        let overSummary = BudgetWidgetSummary(
            usage: over,
            monthExpense: over.spent,
            todayExpense: 1200,
            yesterdayExpense: 2300,
            weekExpense: 12000,
            nextRecurring: nil
        )

        let noBudget = BudgetWidgetSummary(
            usage: nil,
            monthExpense: 58000,
            todayExpense: 1200,
            yesterdayExpense: 2300,
            weekExpense: 9000,
            nextRecurring: nil
        )

        let huge = BudgetUsage(
            budget: 12_000_000,
            spent: 9_876_543,
            today: today,
            periodEnd: periodEnd
        )

        let hugeSummary = BudgetWidgetSummary(
            usage: huge,
            monthExpense: huge.spent,
            todayExpense: 1_234_567,
            yesterdayExpense: 2_345_678,
            weekExpense: 8_765_432,
            nextRecurring: nil
        )

        return [
            ("normal", "通常", .sample(on: today)),
            ("huge", "大きな金額", hugeSummary),
            ("over", "予算超過", overSummary),
            ("nobudget", "予算なし", noBudget),
            ("empty", "空", nil)
        ]
    }

    static func home(
        _ name: String,
        _ label: String,
        _ family: WidgetFamily,
        _ size: CGSize
    ) -> Shape {
        let background = Color(white: 0.97)

        return Shape(name: name, label: label, size: size, background: background) { entry in
            AnyView(BudgetWidgetView(entry: entry, family: family))
        }
    }

    static func lock(
        _ name: String,
        _ label: String,
        _ family: WidgetFamily,
        _ size: CGSize
    ) -> Shape {
        let background = Color(white: 0.2)

        return Shape(name: name, label: label, size: size, background: background) { entry in
            AnyView(
                BudgetLockWidgetView(entry: entry, family: family)
                    .environment(\.colorScheme, .dark)
            )
        }
    }

    static func write(
        _ view: some View,
        title: String,
        variant: String = "",
        to name: String
    ) throws {
        let renderer = ImageRenderer(content: view)

        renderer.scale = 2

        let data = try #require(renderer.uiImage?.pngData())
        let url = URL(fileURLWithPath: directory).appending(path: name)

        try data.write(to: url)

        try SnapshotIndex.record(directory: directory, file: name, title: title, variant: variant)
    }
}
