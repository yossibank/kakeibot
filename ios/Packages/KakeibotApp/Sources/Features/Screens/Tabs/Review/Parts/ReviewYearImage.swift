import Core
import DesignSystem
import FeatureModels
import Foundation
import SwiftUI

struct ReviewYearImage: Equatable {
    let card: ReviewYearSummary
    let palette: ThemePalette
    let style: ThemeStyle
}

extension ReviewYearImage {
    @MainActor
    func pngData() throws -> Data {
        let renderer = ImageRenderer(content: content)

        renderer.scale = 3
        renderer.isOpaque = true

        guard let data = renderer.uiImage?.pngData() else {
            throw CocoaError(.fileWriteUnknown)
        }

        return data
    }

    @MainActor
    func file() throws -> URL {
        let url = URL.temporaryDirectory.appending(path: "\(card.title).png")
        try pngData().write(to: url, options: .atomic)
        return url
    }
}

private extension ReviewYearImage {
    @MainActor
    var content: some View {
        var shown = style
        shown.textSize = .standard

        return VStack(alignment: .leading, spacing: 0) {
            ReviewYearCardView(card: card, rowHeight: Self.rowHeight)

            Spacer(minLength: 0)

            Text("かけいぼっと")
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)
        }
        .padding(Self.inset)
        .frame(width: Self.size.width, height: Self.size.height)
        .background {
            RoundedRectangle(cornerRadius: Radius.l)
                .strokeBorder(Palette.accent.opacity(.muted), lineWidth: 0.75)
                .padding(Spacing.s)
        }
        .background(RadialGradient.reviewGlow)
        .background(Palette.card)
        .environment(\.themeStyle, shown)
        .environment(\.palette, palette)
        .environment(\.colorScheme, palette.isLight ? .light : .dark)
    }
}

private extension ReviewYearImage {
    static let size = CGSize(width: 360, height: 450)
    static let inset: CGFloat = 22
    static let rowHeight: CGFloat = 16.6
}
