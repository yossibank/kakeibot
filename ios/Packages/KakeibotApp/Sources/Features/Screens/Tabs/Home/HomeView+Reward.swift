import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension HomeView {
    var rewardCard: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            CardHeader("ごほうび貯金") {
                HomeCardLink {
                    onAction(.showAssets)
                }
            }

            HStack(spacing: Spacing.m) {
                Image(systemName: "gift")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Palette.gold, in: .circle)

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    AmountText(
                        model.output.rewardBalance,
                        font: .size(.title2),
                        color: Palette.accentStrong
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)

                    Text(model.output.rewardNote)
                        .textFont(.caption)
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            if model.output.rewardGoal != nil {
                HomeProgressBar(ratio: model.output.rewardProgress)
            }
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.l)
        .card()
    }
}
