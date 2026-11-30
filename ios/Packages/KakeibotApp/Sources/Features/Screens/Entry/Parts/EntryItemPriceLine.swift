import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct EntryItemPriceLine: View {
    @Environment(\.themeStyle.corner) private var corner

    let draft: EntryItemModel.Draft
    let onSelect: (EntryItemModel.Target) -> Void
    let onQuantity: (Int) -> Void

    var body: some View {
        HStack(spacing: 4) {
            token(for: .unit) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("単価")
                        .textFont(.footnote)
                        .foregroundStyle(Palette.readoutInk.opacity(labelOpacity(for: .unit)))

                    valueText(Yen.text(draft.unit.amount))
                }
            }

            symbol("×")

            stepButton("minus", step: -1, isEnabled: draft.quantityValue > 1)

            token(for: .quantity) {
                valueText("\(draft.quantityValue)")
                    .frame(minWidth: 18)
            }

            stepButton("plus", step: 1, isEnabled: true)

            Spacer(minLength: 4)

            symbol("=")

            AmountText(
                draft.lineAmount,
                font: .size(.headline, weight: .bold),
                color: draft.isDiscount ? Palette.rose : Palette.readoutInk
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(Palette.readout, in: .rect(cornerRadius: corner.radius(12)))
    }
}

private extension EntryItemPriceLine {
    func token(
        for target: EntryItemModel.Target,
        @ViewBuilder label: () -> some View
    ) -> some View {
        let isSelected = draft.target == target

        return Button {
            onSelect(target)
        } label: {
            label()
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
                .background(
                    isSelected ? Palette.readoutInk.opacity(.soft) : Color.clear,
                    in: .rect(cornerRadius: corner.radius(8))
                )
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    func valueText(_ value: String) -> some View {
        Text(value)
            .displayFont(.headline, weight: .bold)
            .monospacedDigit()
            .foregroundStyle(Palette.readoutInk)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }

    func symbol(_ text: String) -> some View {
        Text(text)
            .textFont(.body)
            .foregroundStyle(Palette.readoutInk.opacity(.medium))
    }

    func stepButton(
        _ systemImage: String,
        step: Int,
        isEnabled: Bool
    ) -> some View {
        Button {
            onQuantity(step)
        } label: {
            Image(systemName: systemImage)
                .sansFont(.caption, weight: .bold)
                .foregroundStyle(Palette.readoutInk
                    .opacity(isEnabled ? 1 : Emphasis.muted.rawValue))
                .frame(width: Self.stepSize, height: Self.stepSize)
                .background(Palette.readoutInk.opacity(.subtle), in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}

private extension EntryItemPriceLine {
    static let stepSize: CGFloat = 30

    func labelOpacity(for target: EntryItemModel.Target) -> Double {
        draft.target == target ? Emphasis.strong.rawValue : Emphasis.medium.rawValue
    }
}
