import Core
@testable import DesignSystem
@testable import FeatureModels
@testable import Features
import SwiftUI
import Testing
import UIKit

@MainActor
struct SnapshotTests {
    @Test
    func render() throws {
        let full = try Self.card(today: "2027-01-05", note: nil, withinBudget: 9)
        let partial = try Self.card(today: "2026-12-12", note: "12/12まで", withinBudget: nil)
        let shifted = try Self.card(
            today: "2027-01-05",
            note: nil,
            withinBudget: 9,
            startsOnFirst: false
        )

        for variant in Self.variants {
            for (name, card) in [("full", full), ("partial", partial), ("shifted", shifted)] {
                let view = ReviewYearShareCard(
                    card: card,
                    isPreparing: name == "partial",
                    onShare: { _, _ in }
                )
                .padding(16)

                try Self.write(
                    view,
                    variant: variant,
                    title: "1 年のまとめ › \(name)",
                    to: "review-year-\(name)"
                )
            }
        }

        for preset in [ThemePreset.white, .black, .rose] {
            for (name, card) in [("full", full), ("partial", partial)] {
                let image = ReviewYearImage(card: card, palette: preset.palette, style: .standard)
                let url = URL(fileURLWithPath: Self.directory)
                    .appending(path: "image-\(name)-\(preset).png")
                try image.pngData().write(to: url)
            }
        }
    }
}

private extension SnapshotTests {
    static func card(
        today text: String,
        note: String?,
        withinBudget: Int?,
        startsOnFirst: Bool = true
    ) throws -> ReviewYearSummary {
        let today = try #require(LocalDate(text))
        let start = try #require(LocalDate("2026-01-01"))

        let offsets = (0..<365).filter { offset in
            let isLongest = (200..<248).contains(offset)
            let isGap = offset == 199 || offset == 248
            return isLongest || (!isGap && offset * 7919 % 100 < 72)
        }

        let streak = ReviewStreak(
            entries: [],
            noSpendDays: Set(offsets.map { start.adding(days: $0) }),
            in: start...min(today, start.adding(days: 364))
        )

        let runs = streak.runs

        let months = try (1...12).map { month in
            let first = try #require(LocalDate(String(format: "2026-%02d-01", month)))
            let next = month == 12
                ? try #require(LocalDate("2027-01-01"))
                : try #require(LocalDate(String(format: "2026-%02d-01", month + 1)))
            let range = first...next.adding(days: -1)
            return ReviewYearSummary.Month(
                title: "\(month)月",
                range: range,
                runs: runs,
                today: today
            )
        }

        return ReviewYearSummary(
            title: "2026年のまとめ",
            note: note,
            months: months,
            recordedDays: streak.days.count,
            longest: streak.longest,
            entryCount: 1286,
            noSpendDays: 41,
            withinBudget: withinBudget,
            startsOnFirst: startsOnFirst
        )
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
        Variant(name: "regular", width: 393, scheme: .dark, textSize: .standard),
        Variant(name: "light", width: 393, scheme: .light, textSize: .standard),
        Variant(name: "narrow", width: 320, scheme: .light, textSize: .large)
    ]

    static func write(
        _ view: some View,
        variant: Variant,
        title: String,
        to name: String
    ) throws {
        let style = ThemeStyle(
            corner: .standard,
            displayFont: .mincho,
            textFont: .gothic,
            textSize: variant.textSize
        )

        let preset: ThemePreset = variant.scheme == .dark ? .black : .white

        let content = view
            .frame(width: variant.width)
            .frame(maxHeight: maxHeight, alignment: .top)
            .clipped()
            .background(Palette.background)
            .environment(\.themeStyle, style)
            .environment(\.palette, preset.palette)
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
            variant: variant.label
        )
    }
}
