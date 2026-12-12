import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var receiptLines: some View {
        VStack(spacing: 0) {
            ForEach(items.output.lines) { line in
                switch line {
                case let .item(index, _, item):
                    itemRow(item, at: index)
                        .id(line.id)
                        .transition(.move(edge: .top).combined(with: .opacity))

                case .live:
                    liveLine
                        .id(line.id)
                        .zIndex(1)
                }
            }
        }
    }

    var reducedMark: some View {
        Text("※")
            .textFont(.caption)
            .foregroundStyle(Palette.text)
    }

    func itemRow(
        _ item: EntryItem.Draft,
        at index: Int
    ) -> some View {
        let isSuspect = model.output.suspectItemIndices.contains(index)
        let isAdded = items.output.isAdded(index)
        let isStruck = items.output.isStruck(index)
        let amountColor = isSuspect
            ? Palette.caution
            : Palette.signed(item.amount, otherwise: Palette.text)

        return SwipeRow(
            id: index,
            openId: Bindable(items.state).presented.row.item,
            actionInset: 2,
            isPeeking: items.output.isPeeking(index)
        ) {
            edit(index)
        } onAction: {
            remove(index)
        } content: {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                itemText(item)

                EntryReceiptLeader()

                AmountText(
                    item.amount,
                    font: .size(.subheadline),
                    color: amountColor
                )
                .layoutPriority(2)
            }
            .opacity(isStruck ? Emphasis.medium.rawValue : 1)
            .overlay {
                Rectangle()
                    .fill(Palette.negative)
                    .frame(height: 1)
                    .scaleEffect(x: isStruck ? 1 : 0, anchor: .leading)
            }
            .padding(.vertical, Spacing.s)
            .padding(.horizontal, Spacing.xs)
            .background {
                itemBackground(isLit: isAdded, isSuspect: isSuspect)
            }
        }
        .padding(.horizontal, -4)
    }
}

private extension EntryItemSheet {
    func itemText(_ item: EntryItem.Draft) -> some View {
        let isNegative = item.amount < 0

        return VStack(alignment: .leading, spacing: 1) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                if items.output.isReduced(item) {
                    reducedMark
                }

                Text(item.trimmedName)
                    .textFont(.subheadline)
                    .foregroundStyle(isNegative ? Palette.negative : Palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                if isNegative {
                    EntryReceiptDiscountBadge()
                }
            }

            if let quantity = EntryItemListModel.quantityText(for: item) {
                Text(quantity)
                    .textFont(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Palette.subtext)
            }
        }
        .padding(.leading, isNegative ? Self.discountIndent : 0)
        .layoutPriority(1)
    }

    func itemBackground(
        isLit: Bool,
        isSuspect: Bool
    ) -> some View {
        ZStack {
            Rectangle()
                .fill(Palette.paper)

            if isLit {
                Rectangle()
                    .fill(Palette.lit.opacity(.subtle))
            } else if isSuspect {
                Rectangle()
                    .fill(Palette.caution.opacity(.subtle))
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(Palette.caution)
                            .frame(width: 2)
                    }
            }
        }
    }
}
