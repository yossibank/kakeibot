import Core
import CoreTransferable
import DesignSystem
import FeatureModels
import SwiftUI
import UniformTypeIdentifiers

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
}

private extension ReviewYearImage {
    @MainActor
    var content: some View {
        var shown = style
        shown.textSize = .standard

        return ReviewYearCardView(card: card)
            .padding(Spacing.xxl)
            .frame(width: Self.size.width, height: Self.size.height)
            .background(RadialGradient.reviewGlow)
            .background(Palette.card)
            .environment(\.themeStyle, shown)
            .environment(\.palette, palette)
            .environment(\.colorScheme, palette.isLight ? .light : .dark)
    }
}

private extension ReviewYearImage {
    static let size = CGSize(width: 360, height: 450)
}

extension ReviewYearImage: Transferable {
    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { image in
            try await image.pngData()
        }
        .suggestedFileName("kakeibot-year.png")
    }
}
