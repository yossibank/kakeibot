import Core
import DesignSystem
import SwiftUI

struct AssetsRewardGoalCard: View {
    let name: String
    let targetAmount: Int
    let remaining: Int
    let progress: Double

    var onBuy: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack(alignment: .firstTextBaseline) {
                Text(name)
                    .textFont(.subheadline, weight: .semibold)
                    .foregroundStyle(Palette.accentStrong)
                    .sharedTextScale()

                Spacer(minLength: 8)

                AmountText(targetAmount, font: .style(.footnote), color: Palette.subtext)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            RatioBar(progress, tint: Palette.accent, height: 8)

            HStack {
                if remaining > 0 || targetAmount == 0 {
                    Text("あと \(Yen.text(remaining))")
                        .textFont(.caption)
                        .monospacedDigit()
                        .foregroundStyle(Palette.accent)
                } else {
                    Text("届きました")
                        .textFont(.caption, weight: .semibold)
                        .foregroundStyle(Palette.accent)
                }

                Spacer()

                if remaining == 0,
                   targetAmount > 0,
                   let onBuy {
                    Button(action: onBuy) {
                        Text("買った")
                            .textFont(.caption, weight: .semibold)
                            .foregroundStyle(Palette.background)
                            .padding(.horizontal, Spacing.l)
                            .padding(.vertical, Spacing.s)
                            .background(Palette.accent, in: .capsule)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(Spacing.l)
        .card()
    }
}
