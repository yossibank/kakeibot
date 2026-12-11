import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var priceRow: some View {
        HStack(spacing: Spacing.s) {
            taxChoice

            Spacer(minLength: 0)

            quantityStepper

            if let editing = draft.editing {
                Button {
                    remove(editing.index)
                } label: {
                    Image(systemName: "trash")
                        .sansFont(.body, weight: .medium)
                        .foregroundStyle(Palette.negative)
                        .frame(width: Self.priceHeight, height: Self.priceHeight)
                        .background(Palette.faint, in: slotShape)
                        .overlay {
                            slotShape
                                .strokeBorder(Palette.negative.opacity(.muted), lineWidth: 1)
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(height: Self.priceHeight)
    }

    var taxChoice: some View {
        HStack(spacing: Spacing.xxs) {
            ForEach(Self.taxRates, id: \.self) { rate in
                let isSelected = rate == draft.taxRate

                Button {
                    items.setTaxRate(rate)
                } label: {
                    Text(Self.taxTitle(of: rate))
                        .textFont(.caption, weight: .medium)
                        .monospacedDigit()
                        .lineLimit(1)
                        .fixedSize()
                        .foregroundStyle(isSelected ? Palette.accentStrong : Palette.subtext)
                        .padding(.horizontal, Spacing.m)
                        .frame(height: Self.priceHeight - 8)
                        .background {
                            if isSelected {
                                innerShape
                                    .fill(Palette.lit.opacity(.soft))
                                    .overlay {
                                        innerShape
                                            .strokeBorder(
                                                Palette.accent.opacity(.muted),
                                                lineWidth: 0.75
                                            )
                                    }
                            }
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(Spacing.xs)
        .background(Palette.faint, in: slotShape)
        .overlay {
            slotShape
                .strokeBorder(Palette.hairline, lineWidth: 1)
        }
    }

    var quantityStepper: some View {
        HStack(spacing: 0) {
            stepButton("minus", step: -1, isEnabled: draft.quantityValue > 1)

            Button {
                items.select(.quantity)
            } label: {
                Text("\(draft.quantityValue)")
                    .displayFont(style: .subheadline, weight: .bold)
                    .monospacedDigit()
                    .foregroundStyle(draft.target == .quantity
                        ? Palette.accentStrong
                        : Palette
                            .text)
                    .frame(minWidth: 32, minHeight: Self.priceHeight)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)

            stepButton("plus", step: 1, isEnabled: true)
        }
        .background(
            draft.target == .quantity ? Palette.lit.opacity(.subtle) : Palette.faint,
            in: slotShape
        )
        .overlay {
            slotShape
                .strokeBorder(
                    draft.target == .quantity ? Palette.accent : Palette.hairline,
                    lineWidth: 1
                )
        }
    }

    func stepButton(
        _ systemImage: String,
        step: Int,
        isEnabled: Bool
    ) -> some View {
        Button {
            items.changeQuantity(by: step)
        } label: {
            Image(systemName: systemImage)
                .sansFont(.small, weight: .semibold)
                .foregroundStyle(isEnabled ? Palette.text : Palette.hint)
                .frame(width: 40, height: Self.priceHeight)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}

private extension EntryItemSheet {
    static let taxRates: [EntryItem.TaxRate?] = [nil, .reduced, .standard]

    var innerShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(Radius.s))
    }

    static func taxTitle(of rate: EntryItem.TaxRate?) -> String {
        switch rate {
        case nil: "税込"
        case .reduced: "8%"
        case .standard: "10%"
        }
    }
}
