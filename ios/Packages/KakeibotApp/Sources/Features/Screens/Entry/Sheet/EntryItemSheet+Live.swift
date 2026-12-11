import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var liveLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
            HStack(alignment: .center, spacing: Spacing.xs) {
                if items.output.isReduced(draft.lineItem) {
                    reducedMark
                }

                Text(draft.trimmedName.isEmpty ? "品名" : draft.trimmedName)
                    .textFont(.subheadline, weight: .bold)
                    .foregroundStyle(liveNameColor)
                    .lineLimit(1)

                if items.output.isNaming {
                    Capsule()
                        .fill(Palette.accent)
                        .frame(width: 2, height: 16)
                }

                if draft.isDiscount {
                    EntryReceiptDiscountBadge()
                }
            }
            .layoutPriority(1)

            EntryReceiptLeader()

            liveAmount
                .layoutPriority(2)
        }
        .padding(Spacing.m)
        .background {
            liveFace
        }
        .padding(.vertical, Spacing.xs)
        .contentShape(.rect)
        .onTapGesture {
            refocus()
        }
    }
}

private extension EntryItemSheet {
    var liveFace: some View {
        ZStack {
            Palette.paper

            LinearGradient(
                colors: [Palette.lit.opacity(.subtle), .clear],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
        .clipShape(liveShape)
        .overlay {
            liveShape
                .strokeBorder(Palette.gold, lineWidth: 1)
        }
        .glow(Palette.glow.opacity(.muted), radius: 4)
    }

    @ViewBuilder
    var liveAmount: some View {
        if draft.hasPrice {
            AmountText(
                draft.lineAmount,
                font: .style(.body, weight: .bold),
                color: draft.isDiscount ? Palette.negative : Palette.accentStrong
            )
            .contentTransition(.numericText())
            .animation(.snappy, value: draft.lineAmount)
        } else {
            Capsule()
                .fill(Palette.outline)
                .frame(width: 44, height: 2)
        }
    }
}

private extension EntryItemSheet {
    var liveShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(Radius.s))
    }

    var liveNameColor: Color {
        if draft.trimmedName.isEmpty {
            return Palette.hint
        }

        return draft.isDiscount ? Palette.negative : Palette.text
    }
}
