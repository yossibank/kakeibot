import Core
import DesignSystem
import SwiftUI

struct WhatsNewItemsScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .add:
            Label("品目", systemImage: "plus")
                .textFont(.caption2, weight: .semibold)
                .foregroundStyle(Palette.accent)
                .padding(.horizontal, Spacing.m)
                .frame(height: 30)
                .overlay {
                    Capsule()
                        .stroke(Palette.accent, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                }
                .whatsNewTapped()

        case .slip:
            itemForm

        case .list:
            FeatureArtSlip(showsRates: true, count: 2)
                .padding(.horizontal, Spacing.xxs)
        }
    }
}

extension WhatsNewItemsScene {
    enum Step: Hashable, Sendable {
        case add
        case slip
        case list
    }
}

private extension WhatsNewItemsScene {
    var itemForm: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("品名")
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)

            Text("牛乳")
                .textFont(.footnote, weight: .semibold)
                .foregroundStyle(Palette.text)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Spacing.s)
                .frame(height: 26)
                .background(Palette.card, in: .rect(cornerRadius: Radius.xs))

            HStack(spacing: Spacing.xs) {
                AmountText(198, font: .size(.caption2, weight: .medium))

                Text("×")
                    .foregroundStyle(Palette.hint)

                Text("2")

                Text("=")
                    .foregroundStyle(Palette.hint)

                AmountText(
                    396,
                    font: .size(.caption2, weight: .medium),
                    color: Palette.accentStrong
                )
                .bold()
            }
            .textFont(.caption2, weight: .medium)
            .monospacedDigit()
            .foregroundStyle(Palette.text)
        }
        .padding(Spacing.s)
        .whatsNewPaper()
    }
}
