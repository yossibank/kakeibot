import Core
import DesignSystem
import SwiftUI

struct WhatsNewDockScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .store:
            storeForm

        case .dock:
            VStack(spacing: Spacing.s) {
                FeatureArtSlip(showsRates: false, count: 2)

                dock
            }
            .padding(.horizontal, Spacing.xs)

        case .receipt:
            FeatureArtSlip(showsRates: false, showsTotal: true)
                .padding(.horizontal, Spacing.xs)
        }
    }
}

extension WhatsNewDockScene {
    enum Step: Hashable, Sendable {
        case store
        case dock
        case receipt
    }
}

private extension WhatsNewDockScene {
    var storeForm: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("店名")
                .textFont(size: .micro)
                .foregroundStyle(Palette.subtext)

            HStack(spacing: 1) {
                Text("スーパー")
                    .textFont(size: .small, weight: .semibold)
                    .foregroundStyle(Palette.text)

                Rectangle()
                    .fill(Palette.accent)
                    .frame(width: 1.5, height: 14)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, Spacing.s)
            .frame(height: 26)
            .background(Palette.card, in: .rect(cornerRadius: Radius.xs))
        }
        .padding(Spacing.s)
        .whatsNewPaper()
    }

    var dock: some View {
        HStack(spacing: Spacing.xs) {
            slot("品名") {
                Text(Self.added.name)
                    .foregroundStyle(Palette.text)
            }

            slot("金額") {
                AmountText(
                    Self.added.amount,
                    font: .size(.caption, weight: .semibold),
                    color: Palette.text
                )
            }

            Image(systemName: "plus")
                .textFont(size: .caption, weight: .bold)
                .foregroundStyle(.white)
                .frame(width: 28, height: 34)
                .goldBackground(in: RoundedRectangle(cornerRadius: Radius.s))
                .whatsNewTapped()
        }
    }

    func slot(
        _ title: String,
        @ViewBuilder value: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(title)
                .textFont(size: .micro)
                .foregroundStyle(Palette.hint)

            value()
                .textFont(size: .caption, weight: .semibold)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.xs)
        .frame(height: 34)
        .background(Palette.card, in: .rect(cornerRadius: Radius.s))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.s)
                .stroke(Palette.hairline, lineWidth: 1)
        }
    }
}

private extension WhatsNewDockScene {
    static let added = FeatureArtSample.items[2]
}
