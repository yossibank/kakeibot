import Core
@testable import DesignSystem
@testable import FeatureModels
@testable import Features
import Store
import SwiftUI
import Testing
import UIKit

@MainActor
struct SnapshotTests {
    @Test
    func render() async throws {
        let parts = try ScreenParts(
            database: AppDatabase.inMemory(),
            clock: .fixed(Date(timeIntervalSince1970: 1_791_774_000))
        )
        let device = ContactDevice(model: "iPhone 17", system: "26.2", app: "1.12.0")
        let sender = ContactSender { _ in }

        for variant in Self.variants {
            let empty = FeedbackModel(parts: parts, sender: sender, device: device)
            try Self.write(
                FeedbackView(model: empty),
                variant: variant,
                title: "設定 › ご意見・機能要望 › 選ぶ前",
                to: "feedback-empty"
            )

            let filled = FeedbackModel(parts: parts, sender: sender, device: device)
            filled.choose(.wish)
            filled.toggle(.review)
            filled.state.fields.text = "カテゴリごとに、去年の同じ月と比べたい"
            filled.state.fields.wantsReply = true
            filled.state.fields.email = "kakei@example.com"
            try Self.write(
                FeedbackView(model: filled),
                variant: variant,
                title: "設定 › ご意見・機能要望 › 書いた後",
                to: "feedback-filled"
            )

            await filled.send()
            try Self.write(
                FeedbackView(model: filled),
                variant: variant,
                title: "設定 › ご意見・機能要望 › 送った後",
                to: "feedback-sent"
            )

            let support = SupportModel(parts: parts, sender: sender, device: device)
            try Self.write(
                SupportView(model: support),
                variant: variant,
                title: "設定 › ご質問・不具合 › 選ぶ前",
                to: "support-empty"
            )

            support.choose(.sync)
            support.choose(.update)
            support.state.fields.email = "kakei@"
            try Self.write(
                SupportView(model: support),
                variant: variant,
                title: "設定 › ご質問・不具合 › 同期・メールが途中",
                to: "support-sync"
            )

            let usage = SupportModel(parts: parts, sender: sender, device: device)
            usage.choose(.usage)
            try Self.write(
                SupportView(model: usage),
                variant: variant,
                title: "設定 › ご質問・不具合 › 使い方",
                to: "support-usage"
            )

            support.state.fields.email = ""
            await support.send()
            try Self.write(
                SupportView(model: support),
                variant: variant,
                title: "設定 › ご質問・不具合 › 送った後",
                to: "support-sent"
            )
        }
    }
}

extension SnapshotTests {
    struct Variant {
        let name: String
        let width: CGFloat
        let scheme: ColorScheme
        let textSize: ThemeTextSize

        var label: String {
            let parts = ["幅 \(Int(width))", scheme == .dark ? "ダーク" : "ライト"]
            return (parts + (textSize == .large ? ["文字大"] : [])).joined(separator: "・")
        }
    }
}

private extension SnapshotTests {
    static let directory = "__OUT__"

    static let variants = [
        Variant(name: "regular-light", width: 393, scheme: .light, textSize: .standard),
        Variant(name: "narrow-dark", width: 320, scheme: .dark, textSize: .large)
    ]

    static func write(
        _ view: some View,
        variant: Variant,
        title: String,
        to name: String
    ) throws {
        let palette = ThemeLook.followsDevice.palette(isDark: variant.scheme == .dark)
        let style = ThemeStyle(
            corner: .standard,
            displayFont: .mincho,
            textFont: .gothic,
            textSize: variant.textSize
        )

        let content = view
            .frame(width: variant.width)
            .frame(maxHeight: 2400, alignment: .top)
            .clipped()
            .background(Palette.background)
            .environment(\.themeStyle, style)
            .environment(\.palette, palette)
            .environment(\.colorScheme, variant.scheme)

        let renderer = ImageRenderer(content: content)

        renderer.scale = 2
        renderer.proposedSize = ProposedViewSize(width: variant.width, height: nil)

        let data = try #require(renderer.uiImage?.pngData())
        let file = "\(name)-\(variant.name).png"

        try data.write(to: URL(fileURLWithPath: directory).appending(path: file))
        try SnapshotIndex.record(
            directory: directory,
            file: file,
            title: title,
            variant: variant.label
        )
    }
}
