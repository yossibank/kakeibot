import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var breakdown: some View {
        let totals = model.state.receipt.totals

        return VStack(spacing: Spacing.m) {
            EntryReceiptRule(style: .dashed)

            summaryLine("小計", amount: totals.subtotal)

            if !totals.taxes.isEmpty {
                taxModeLine

                EntryReceiptTaxGrid(
                    taxes: totals.taxes,
                    taxIncluded: model.state.receipt.taxIncluded
                )
            }

            if model.output.hasItemAdjustment {
                adjustmentLine

                if !model.output.suspectItemIndices.isEmpty {
                    suspectHint
                }
            }

            if items.output.marksReduced {
                Text("※ は軽減税率（8%）の品目")
                    .textFont(.caption2)
                    .foregroundStyle(Palette.subtext)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .transition(.opacity)
    }
}

private extension EntryItemSheet {
    var adjustmentLine: some View {
        HStack(spacing: Spacing.s) {
            Text("差額")
                .textFont(.subheadline)
                .foregroundStyle(Palette.caution)

            Button {
                model.adjustToItems()
            } label: {
                Text("調整")
                    .textFont(.caption, weight: .semibold)
                    .foregroundStyle(Palette.accent)
                    .padding(.horizontal, Spacing.m)
                    .padding(.vertical, Spacing.xs)
                    .overlay {
                        Capsule()
                            .stroke(Palette.accent.opacity(.medium), lineWidth: 1)
                    }
                    .frame(minHeight: 32)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .disabled(!model.state.receipt.canAdjust)

            Spacer()

            AmountText(
                model.output.itemAdjustment,
                font: .size(.subheadline),
                color: Palette.caution
            )
        }
    }

    var taxModeLine: some View {
        HStack(spacing: Spacing.xs) {
            Text("税の計算")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)

            Spacer()

            CapsulePicker(
                selection: Binding(
                    get: { model.state.receipt.taxIncluded },
                    set: { model.setTaxIncluded($0) }
                ),
                options: Self.taxModeOptions,
                size: .small
            )
            .frame(width: Self.taxModeWidth)
        }
    }

    var suspectHint: some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: "exclamationmark.magnifyingglass")

            Text("色の付いた行が、読み違えているかもしれません")
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .textFont(.caption)
        .foregroundStyle(Palette.caution)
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

            AmountText(amount, font: .size(.subheadline), color: Palette.text)
        }
    }
}
