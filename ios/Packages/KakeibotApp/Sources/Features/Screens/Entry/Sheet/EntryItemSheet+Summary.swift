import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var summary: some View {
        VStack(spacing: 12) {
            EntryReceiptRule(style: .dashed)

            summaryLine("小計", amount: model.output.itemTotals.subtotal)

            if !model.output.itemTotals.taxes.isEmpty {
                taxModeLine

                EntryReceiptTaxGrid(
                    taxes: model.output.itemTotals.taxes,
                    taxIncluded: model.state.items.taxIncluded
                )
            }

            if model.output.hasItemAdjustment {
                adjustmentLine

                if !model.output.suspectItemIndices.isEmpty {
                    suspectHint
                }
            }

            EntryReceiptRule(style: .double)

            receiptTotal

            if !items.output.isEmpty {
                receiptCount
            }
        }
    }
}

private extension EntryItemSheet {
    var receiptTotal: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("合計")
                .textFont(.subheadline, weight: .semibold)
                .foregroundStyle(Palette.text)

            Spacer()

            AmountText(
                model.output.amount,
                font: .size(.title, weight: .bold),
                color: Palette.accentStrong
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
    }

    var receiptCount: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("お買上点数")
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)

                Spacer()

                Text("\(model.output.itemCount)点")
                    .textFont(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Palette.subtext)
            }

            if items.output.marksReduced {
                Text("※ は軽減税率（8%）の品目")
                    .textFont(.caption2)
                    .foregroundStyle(Palette.subtext)
            }
        }
    }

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
