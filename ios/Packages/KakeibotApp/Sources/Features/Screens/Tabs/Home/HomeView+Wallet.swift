import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension HomeView {
    var walletCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardHeader("口座の残高") {
                HomeCardLink {
                    onAction(.showAssets)
                }
            }

            if model.output.walletBalances.isEmpty {
                Text("口座がありません")
                    .textFont(.footnote)
                    .foregroundStyle(Palette.subtext)
                    .padding(.vertical, Spacing.l)
            } else {
                ForEach(model.output.walletBalances) { wallet in
                    HStack(spacing: Spacing.m) {
                        IconTile(wallet.icon, size: 32)

                        Text(wallet.name)
                            .textFont(.subheadline)
                            .foregroundStyle(Palette.text)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)

                        Spacer(minLength: Spacing.s)

                        AmountText(
                            wallet.balance,
                            font: .size(.callout),
                            color: Palette.signed(wallet.balance, otherwise: Palette.text)
                        )
                        .fixedSize()
                    }
                    .padding(.vertical, Spacing.s)
                    .topHairline()
                }
            }
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.s)
        .card()
        .sharesTextScale(id: model.output.walletBalances.map(\.name))
    }
}
