import Core
import SwiftUI

public struct TemplateCard<Name: View, Amount: View>: View {
    @Environment(\.themeStyle.textFont) private var textFont
    @Environment(\.themeStyle) private var themeStyle

    let icon: Icon?
    let detail: String
    let size: TemplateCardSize
    let name: Name
    let amount: Amount

    public init(
        icon: Icon?,
        detail: String,
        size: TemplateCardSize = .regular,
        @ViewBuilder name: () -> Name,
        @ViewBuilder amount: () -> Amount
    ) {
        self.icon = icon
        self.detail = detail
        self.size = size
        self.name = name()
        self.amount = amount()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: size.spacing) {
            HStack(spacing: size.gap) {
                IconTile(icon, size: size.badge.diameter)

                VStack(alignment: .leading, spacing: size.textSpacing) {
                    name
                        .lineLimit(size.nameLines)
                        .minimumScaleFactor(size.nameScale)

                    Text(detail)
                        .font(size.detailFont(in: themeStyle))
                        .tracking(1)
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }

            Rectangle()
                .fill(Palette.lit.opacity(.soft))
                .frame(height: 0.5)

            amount
                .frame(
                    maxWidth: .infinity,
                    minHeight: size.amountHeight,
                    maxHeight: size.amountHeight,
                    alignment: .leading
                )
        }
        .padding(.horizontal, size.padding)
        .frame(maxWidth: .infinity)
        .frame(height: size.height)
        .card(cornerRadius: size.cornerRadius)
    }
}

public extension TemplateCard where Name == TemplateCardTitle, Amount == TemplateCardAmount {
    init(
        icon: Icon?,
        name: String,
        detail: String,
        amount: Int?,
        size: TemplateCardSize = .regular
    ) {
        self.init(
            icon: icon,
            detail: detail,
            size: size
        ) {
            TemplateCardTitle(name: name, size: size)
        } amount: {
            TemplateCardAmount(amount: amount, size: size)
        }
    }
}

#Preview {
    VStack(spacing: Spacing.xl) {
        TemplateCard(icon: nil, name: "ランチ", detail: "食費・財布", amount: 980, size: .large)

        HStack(spacing: Spacing.s) {
            TemplateCard(icon: nil, name: "コーヒー", detail: "カフェ・財布", amount: 450)
            TemplateCard(icon: nil, name: "定期", detail: "交通・銀行", amount: nil)
        }
    }
    .padding()
    .background(Palette.background)
}
