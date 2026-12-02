import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var liveLine: some View {
        HStack(spacing: 12) {
            cancelMark

            VStack(spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        if items.output.isReduced(draft.lineItem) {
                            reducedMark
                        }

                        liveName

                        if draft.isDiscount {
                            EntryReceiptDiscountBadge()
                        }
                    }
                    .layoutPriority(1)

                    liveLeader

                    liveAmount
                        .layoutPriority(2)
                }
                .frame(height: Self.liveRowHeight)

                HStack(spacing: 8) {
                    Text(items.output.liveQuantityText)
                        .displayFont(style: .caption)
                        .foregroundStyle(draft.hasPrice ? Palette.subtext : Palette.hint)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Spacer(minLength: 8)

                    taxChoice
                }
                .frame(height: Self.liveRowHeight)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background {
            liveFace
        }
        .padding(.horizontal, -12)
        .padding(.vertical, 4)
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
        .glow(Palette.glow.opacity(.strong), radius: 10)
    }

    var liveLeader: some View {
        ViewThatFits(in: .horizontal) {
            EntryRuleShape()
                .stroke(
                    Palette.accent.opacity(.medium),
                    style: StrokeStyle(lineWidth: 1.2, lineCap: .round, dash: [0.1, 4])
                )
                .frame(minWidth: Self.liveLeaderMinWidth, maxWidth: .infinity)

            Color.clear
                .frame(maxWidth: .infinity)
        }
        .frame(height: 2)
        .alignmentGuide(.firstTextBaseline) { dimensions in
            dimensions[.bottom] + 3
        }
    }

    var cancelMark: some View {
        Button {
            closeSlip()
        } label: {
            Image(systemName: "xmark")
                .sansFont(.micro, weight: .bold)
                .foregroundStyle(Palette.accentStrong)
                .frame(width: Self.markSize, height: Self.markSize)
                .background(Palette.lit.opacity(.soft), in: .circle)
                .tapArea(12)
        }
        .buttonStyle(.plain)
    }

    var taxChoice: some View {
        HStack(spacing: 2) {
            ForEach(Self.taxRates, id: \.self) { rate in
                let isSelected = rate == draft.taxRate

                Button {
                    items.setTaxRate(rate)
                } label: {
                    Text(Self.taxTitle(of: rate))
                        .textFont(.caption, weight: isSelected ? .bold : .regular)
                        .monospacedDigit()
                        .foregroundStyle(isSelected ? Palette.accentStrong : Palette.subtext)
                        .padding(.horizontal, 8)
                        .frame(height: Self.liveRowHeight)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(Palette.lit.opacity(.soft))
                            }
                        }
                        .tapArea(EdgeInsets(top: 10, leading: 4, bottom: 10, trailing: 4))
                }
                .buttonStyle(.plain)
            }
        }
        .opacity(items.output.isNaming ? 0 : 1)
        .allowsHitTesting(!items.output.isNaming)
        .animation(.snappy, value: items.output.isNaming)
    }

    @ViewBuilder
    var liveName: some View {
        if items.output.isNaming {
            Text(draft.name.isEmpty ? Self.namePrompt : draft.name)
                .textFont(.subheadline, weight: .bold)
                .lineLimit(1)
                .hidden()
                .padding(.trailing, 2)
                .overlay(alignment: .leading) {
                    TextField(
                        "品名",
                        text: Bindable(items.state).fields.draft.name,
                        prompt: Text(Self.namePrompt).foregroundStyle(Palette.hint)
                    )
                    .textFont(.subheadline, weight: .bold)
                    .foregroundStyle(Palette.text)
                    .tint(Palette.accent)
                    .submitLabel(.next)
                    .focused($focus, equals: .name)
                    .onSubmit {
                        items.showAmount()
                    }
                }
        } else {
            Button {
                items.showName()
            } label: {
                Text(draft.trimmedName)
                    .textFont(.subheadline, weight: .bold)
                    .foregroundStyle(draft.isDiscount ? Palette.rose : Palette.text)
                    .lineLimit(1)
                    .padding(.trailing, 2)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    var liveAmount: some View {
        if draft.hasPrice {
            AmountText(
                draft.lineAmount,
                font: Self.liveAmountFont,
                color: draft.isDiscount ? Palette.rose : Palette.accentStrong
            )
            .contentTransition(.numericText())
            .animation(.snappy, value: draft.lineAmount)
        } else {
            AmountText(100, font: Self.liveAmountFont, color: Palette.text)
                .hidden()
                .overlay(alignment: .bottom) {
                    Group {
                        if items.output.isNaming {
                            Palette.outline
                        } else {
                            Palette.gold
                        }
                    }
                    .frame(height: items.output.isNaming ? 1 : 1.5)
                    .clipShape(.capsule)
                }
        }
    }
}

private extension EntryItemSheet {
    static let liveRowHeight: CGFloat = 24
    static let liveLeaderMinWidth: CGFloat = 24
    static let namePrompt = "品名を入れる"
    static let liveAmountFont: AmountText.FontSpec = .style(.body, weight: .bold)
    static let taxRates: [EntryItem.TaxRate?] = [nil, .reduced, .standard]

    var liveShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(8))
    }

    static func taxTitle(of rate: EntryItem.TaxRate?) -> String {
        switch rate {
        case nil: "税込"
        case .reduced: "8%"
        case .standard: "10%"
        }
    }
}
