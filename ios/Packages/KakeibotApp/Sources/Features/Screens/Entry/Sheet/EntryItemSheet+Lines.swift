import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var adjustmentLine: some View {
        HStack(spacing: 8) {
            Text("差額")
                .textFont(.subheadline)
                .foregroundStyle(Palette.amber)

            Button {
                model.adjustToItems()
            } label: {
                Text("調整")
                    .textFont(.caption, weight: .semibold)
                    .foregroundStyle(Palette.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .overlay {
                        Capsule()
                            .stroke(Palette.accent.opacity(.medium), lineWidth: 1)
                    }
                    .frame(minHeight: 32)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(!model.output.canAdjustToItems)

            Spacer()

            AmountText(
                model.output.itemAdjustment,
                font: .style(.subheadline),
                color: Palette.amber
            )
        }
    }

    var taxModeLine: some View {
        HStack(spacing: 4) {
            Text("税の計算")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)

            Spacer()

            CapsulePicker(
                selection: Binding(
                    get: { model.state.items.taxIncluded },
                    set: { model.setTaxIncluded($0) }
                ),
                options: Self.taxModeOptions,
                size: .small
            )
            .frame(width: Self.taxModeWidth)
        }
    }

    var suspectHint: some View {
        HStack(spacing: 4) {
            Image(systemName: "exclamationmark.magnifyingglass")

            Text("色の付いた行が、読み違えているかもしれません")
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .textFont(.caption)
        .foregroundStyle(Palette.amber)
    }

    func itemRow(
        _ item: EntryItem.Draft,
        at index: Int
    ) -> some View {
        let isEditing = items.state.presented.isSlipOpen && draft.isEditing(index)
        let isSuspect = model.output.suspectItemIndices.contains(index)
        let isNegative = item.amount < 0
        let amountColor = isSuspect ? Palette.amber : isNegative ? Palette.rose : Palette.text

        return SwipeRow(
            id: index,
            openId: Bindable(items.state).presented.row.item,
            actionInset: 2
        ) {
            edit(index)
        } onAction: {
            remove(index)
        } content: {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                itemText(item, isNegative: isNegative)

                EntryReceiptLeader()

                AmountText(
                    item.amount,
                    font: .style(.subheadline),
                    color: amountColor
                )
                .layoutPriority(1)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
            .background {
                itemBackground(isEditing: isEditing, isSuspect: isSuspect)
            }
        }
        .padding(.horizontal, -4)
    }

    func summaryLine(
        _ title: String,
        amount: Int
    ) -> some View {
        HStack {
            Text(title)
                .textFont(.subheadline)
                .foregroundStyle(Palette.subtext)

            Spacer()

            AmountText(amount, font: .style(.subheadline), color: Palette.text)
        }
    }
}
