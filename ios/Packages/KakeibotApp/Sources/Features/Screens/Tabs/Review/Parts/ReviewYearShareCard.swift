import DesignSystem
import FeatureModels
import SwiftUI

struct ReviewYearShareCard: View {
    @Environment(\.palette) private var palette
    @Environment(\.themeStyle) private var style

    let card: ReviewYearSummary

    var body: some View {
        let image = ReviewYearImage(card: card, palette: palette, style: style)
        let preview = SharePreview(card.title, image: image)

        VStack(spacing: Spacing.l) {
            ReviewYearCardView(card: card)

            ShareLink(item: image, preview: preview) {
                Label("画像で共有", systemImage: "square.and.arrow.up")
                    .textFont(.footnote, weight: .bold)
                    .foregroundStyle(Palette.accent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.m)
                    .background(Palette.lit.opacity(.faint), in: .rect(cornerRadius: Radius.l))
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .reviewHero()
    }
}
