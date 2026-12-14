import DesignSystem
import FeatureModels
import SwiftUI

struct ReviewYearShareCard: View {
    @Environment(\.palette) private var palette
    @Environment(\.themeStyle) private var style

    @State private var layout = Layout()

    let card: ReviewYearSummary
    let isPreparing: Bool
    let onShare: (ReviewYearImage, CGRect) -> Void

    var body: some View {
        VStack(spacing: Spacing.l) {
            ReviewYearCardView(card: card, rowHeight: 13.5)

            Button {
                onShare(
                    ReviewYearImage(card: card, palette: palette, style: style),
                    layout.button
                )
            } label: {
                shareLabel
            }
            .buttonStyle(.plain)
            .onGeometryChange(for: CGRect.self) { proxy in
                proxy.frame(in: .global)
            } action: { frame in
                layout.button = frame
            }
        }
        .reviewHero()
    }
}

private extension ReviewYearShareCard {
    struct Layout {
        var button = CGRect.zero
    }
}

private extension ReviewYearShareCard {
    var shareLabel: some View {
        ZStack {
            Label("画像で共有", systemImage: "square.and.arrow.up")
                .opacity(isPreparing ? 0 : 1)

            HStack(spacing: Spacing.s) {
                ProgressView()
                    .controlSize(.small)
                    .tint(Palette.accent)

                Text("画像を作っています")
            }
            .opacity(isPreparing ? 1 : 0)
        }
        .textFont(.footnote, weight: .bold)
        .foregroundStyle(Palette.accent)
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.m)
        .background(Palette.lit.opacity(.faint), in: .rect(cornerRadius: Radius.l))
        .contentShape(.rect)
    }
}
