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
        let lastYear = ReviewLastYear(
            name: "去年の10月",
            note: "去年の 10/17 まで",
            total: 184_200,
            previousTotal: 171_800,
            rows: [
                Self.row("食費", amount: 41200, previousAmount: 36000),
                Self.row("光熱費", amount: 14300, previousAmount: 12200),
                Self.row("子どもの習い事と教材", amount: 0, previousAmount: 1400)
            ]
        )

        for variant in Self.variants {
            for (name, isUnlocked) in [("pro", true), ("free", false)] {
                let view = ReviewLastYearCard(
                    lastYear: lastYear,
                    isUnlocked: isUnlocked,
                    onOpen: { _ in },
                    onUnlock: {}
                )
                .padding(16)

                try Self.write(
                    view,
                    variant: variant,
                    title: "去年の同じ月と比べる › \(name)",
                    to: "review-last-year-\(name)"
                )
            }
        }
    }
}

private extension SnapshotTests {
    static func row(
        _ name: String,
        amount: Int,
        previousAmount: Int
    ) -> ReviewLastYear.Row {
        let share = ReviewModel.Share(
            id: .recurring,
            name: name,
            icon: nil,
            amount: amount,
            ratio: 0,
            usage: nil
        )

        return ReviewLastYear.Row(
            id: EntryCategory.ID(),
            name: name,
            amount: amount,
            previousAmount: previousAmount,
            share: amount > 0 ? share : nil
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
