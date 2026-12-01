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
        HStack(spacing: 8) {
            Button {
                onSelect(.unit)
            } label: {
                HStack(spacing: 4) {
                    Text("単価")
                        .textFont(.caption, weight: .semibold)
                        .foregroundStyle(Palette.subtext)

                    Spacer(minLength: 4)

                    valueText(Yen.text(draft.unit.amount), isDimmed: draft.unit.amount == 0)

                    caret(for: .unit)
                }
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: Self.height)
                .background {
                    field(for: .unit)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)

            Text("×")
                .textFont(.body)
                .foregroundStyle(Palette.subtext)

            HStack(spacing: 0) {
                stepButton("minus", step: -1, isEnabled: draft.quantityValue > 1)

                Button {
                    onSelect(.quantity)
                } label: {
                    HStack(spacing: 4) {
                        valueText("\(draft.quantityValue)", isDimmed: false)

                        caret(for: .quantity)
                    }
                    .frame(minWidth: 36, minHeight: Self.height)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)

                stepButton("plus", step: 1, isEnabled: true)
            }
            .background {
                field(for: .quantity)
            }
        }
    }
}

private extension EntryItemPriceLine {
    func field(for target: EntryItemModel.Target) -> some View {
        let isSelected = draft.target == target
        let shape = RoundedRectangle(cornerRadius: corner.radius(12))

        return shape
            .fill(isSelected ? Palette.lit.opacity(.subtle) : Palette.faint)
            .overlay {
                shape
                    .strokeBorder(
                        isSelected ? Palette.accent : Palette.hairline,
                        lineWidth: isSelected ? 1.5 : 1
                    )
            }
    }

    @ViewBuilder
    func caret(for target: EntryItemModel.Target) -> some View {
        if draft.target == target {
            Capsule()
                .fill(Palette.accent)
                .frame(width: 2, height: 20)
        }
    }

    func valueText(
        _ value: String,
        isDimmed: Bool
    ) -> some View {
        Text(value)
            .displayFont(.headline, weight: .bold)
            .monospacedDigit()
            .foregroundStyle(isDimmed ? Palette.hint : Palette.text)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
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
                .sansFont(.small, weight: .bold)
                .foregroundStyle(isEnabled ? Palette.accentStrong : Palette.hint)
                .frame(width: Self.height, height: Self.height)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}

private extension EntryItemPriceLine {
    static let height: CGFloat = 44
}
