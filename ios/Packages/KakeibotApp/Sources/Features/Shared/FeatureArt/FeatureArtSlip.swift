import Core
import DesignSystem
import SwiftUI

struct FeatureArtSlip: View {
    var showsRates = true
    var showsTotal = false
    var count = FeatureArtSample.items.count

    var body: some View {
        VStack(spacing: Spacing.xs) {
            ForEach(FeatureArtSample.items.prefix(count), id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                    Text(item.name)
                        .foregroundStyle(Palette.text)
                        .fixedSize()

                    if showsRates {
                        EntryReceiptTaxRateBadge(rate: item.rate)
                    }

                    EntryReceiptLeader()

                    AmountText(item.amount, font: .size(.caption), color: Palette.text)
                        .fixedSize()
                }
            }

            if showsTotal {
                EntryReceiptRule(style: .double)

                HStack(alignment: .firstTextBaseline) {
                    Text("合計")
                        .foregroundStyle(Palette.text)

                    Spacer(minLength: 4)

                    AmountText(
                        FeatureArtSample.total,
                        font: .size(.small, weight: .bold),
                        color: Palette.accentStrong
                    )
                }
            }
        }
        .textFont(size: .caption)
        .padding(.horizontal, Spacing.s)
        .padding(.top, Spacing.s)
        .padding(.bottom, 8 + Self.tooth / 2)
        .background {
            EntryReceiptShape(tooth: Self.tooth, hasTopEdge: false)
                .fill(Palette.paper)
                .shadow(color: Palette.shadow.opacity(.muted), radius: 3, y: 1)
        }
        .overlay {
            EntryReceiptShape(tooth: Self.tooth, hasTopEdge: false)
                .stroke(Palette.paperEdge, lineWidth: 1)
        }
    }
}

private extension FeatureArtSlip {
    static let tooth: CGFloat = 6
}
