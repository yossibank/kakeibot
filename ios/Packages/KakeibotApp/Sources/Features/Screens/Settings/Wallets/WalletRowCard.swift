import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct WalletRowCard<Leading: View>: View {
    let name: String
    let kind: Wallet.Kind
    let amount: Int
    let caption: String?
    let isShared: Bool
    let icon: Leading

    init(
        name: String,
        kind: Wallet.Kind,
        amount: Int,
        caption: String? = nil,
        isShared: Bool = false,
        @ViewBuilder icon: () -> Leading
    ) {
        self.name = name
        self.kind = kind
        self.amount = amount
        self.caption = caption
        self.isShared = isShared
        self.icon = icon()
    }

    var body: some View {
        HStack(spacing: Spacing.l) {
            icon

            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.xs) {
                    Text(name)
                        .textFont(.subheadline)
                        .foregroundStyle(Palette.text)
                        .sharedTextScale()

                    if isShared {
                        SharedMark()
                    }
                }

                Text(kind.title)
                    .textFont(.caption2)
                    .tracking(1)
                    .foregroundStyle(Palette.subtext)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: Spacing.xxs) {
                if let caption {
                    Text(caption)
                        .textFont(.caption2)
                        .foregroundStyle(Palette.subtext)
                }

                AmountText(amount, font: .size(.callout), color: amountColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
        .padding(.horizontal, Spacing.l)
        .frame(height: Self.height)
        .card()
    }
}

extension WalletRowCard {
    static var height: CGFloat {
        68
    }
}

private extension WalletRowCard {
    var amountColor: Color {
        kind.role.balanceColor(amount)
    }
}
