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

                    EntryReceiptLeader()

                    liveAmount
                        .layoutPriority(2)
                }

                HStack(spacing: 8) {
                    Text(items.output.liveQuantityText)
                        .textFont(.caption)
                        .monospacedDigit()
                        .foregroundStyle(draft.hasPrice ? Palette.subtext : Palette.hint)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Spacer(minLength: 8)

                    taxPicker
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background {
            RoundedRectangle(cornerRadius: corner.radius(8))
                .fill(Palette.faint)
                .strokeBorder(Palette.accent, lineWidth: 1.5)
        }
        .padding(.horizontal, -12)
        .padding(.vertical, 4)
    }

    func itemRow(
        _ item: EntryItem.Draft,
        at index: Int
    ) -> some View {
        let isSuspect = model.output.suspectItemIndices.contains(index)
        let isAdded = items.output.isAdded(index)
        let amountColor = isSuspect ? Palette.amber : item.amount < 0 ? Palette.rose : Palette.text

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
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                itemText(item)

                EntryReceiptLeader()

                AmountText(
                    item.amount,
                    font: .style(.subheadline),
                    color: amountColor
                )
                .layoutPriority(2)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
            .background {
                itemBackground(isLit: isAdded, isSuspect: isSuspect)
            }
        }
        .padding(.horizontal, -4)
    }

    func cancelledRow(_ removed: EntryModel.RemovedItem) -> some View {
        HStack(spacing: 8) {
            Text(removed.item.trimmedName)
                .textFont(.subheadline)
                .strikethrough(color: Palette.rose)
                .foregroundStyle(Palette.hint)
                .lineLimit(1)

            Spacer(minLength: 8)

            Button {
                restore(removed.id)
            } label: {
                Label("戻す", systemImage: "arrow.uturn.backward")
                    .textFont(.caption, weight: .semibold)
                    .foregroundStyle(Palette.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .overlay {
                        Capsule()
                            .stroke(Palette.outline, lineWidth: 1)
                    }
                    .frame(minHeight: 32)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)

            AmountText(removed.item.amount, font: .style(.subheadline), color: Palette.hint)
                .strikethrough(color: Palette.rose)
        }
        .padding(.vertical, 8)
        .overlay {
            EntryReceiptVoidBadge()
                .offset(x: -30)
                .allowsHitTesting(false)
        }
    }
}

private extension EntryItemSheet {
    var cancelMark: some View {
        Button {
            closeSlip()
        } label: {
            Image(systemName: "xmark")
                .sansFont(.micro, weight: .bold)
                .foregroundStyle(Palette.subtext)
                .frame(width: Self.markSize, height: Self.markSize)
                .overlay {
                    Circle()
                        .strokeBorder(Palette.outline, lineWidth: 1)
                }
                .tapArea(12)
        }
        .buttonStyle(.plain)
    }

    var taxPicker: some View {
        CapsulePicker(
            selection: Binding(
                get: { draft.taxRate },
                set: { items.setTaxRate($0) }
            ),
            options: Self.taxRateOptions,
            size: .small
        )
        .frame(width: Self.taxRateWidth)
    }

    @ViewBuilder
    var liveName: some View {
        if items.output.isNaming {
            TextField(
                "品名",
                text: Bindable(items.state).fields.draft.name,
                prompt: Text("品名を入れる").foregroundStyle(Palette.hint)
            )
            .textFont(.subheadline, weight: .semibold)
            .foregroundStyle(Palette.text)
            .tint(Palette.accent)
            .submitLabel(.next)
            .focused($focus, equals: .name)
            .onSubmit {
                items.showAmount()
            }
        } else {
            Button {
                items.showName()
            } label: {
                Text(draft.trimmedName)
                    .textFont(.subheadline, weight: .semibold)
                    .foregroundStyle(draft.isDiscount ? Palette.rose : Palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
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
                font: .style(.subheadline, weight: .semibold),
                color: draft.isDiscount ? Palette.rose : Palette.accentStrong
            )
        } else {
            Text("¥—")
                .textFont(.subheadline)
                .foregroundStyle(Palette.hint)
        }
    }

    var reducedMark: some View {
        Text("※")
            .textFont(.caption)
            .foregroundStyle(Palette.text)
    }

    func itemText(_ item: EntryItem.Draft) -> some View {
        let isNegative = item.amount < 0

        return VStack(alignment: .leading, spacing: 1) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                if items.output.isReduced(item) {
                    reducedMark
                }

                Text(item.trimmedName)
                    .textFont(.subheadline)
                    .foregroundStyle(isNegative ? Palette.rose : Palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                if isNegative {
                    EntryReceiptDiscountBadge()
                }
            }

            if let quantity = EntryModel.quantityText(for: item) {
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
                    .fill(Palette.amber.opacity(.subtle))
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(Palette.amber)
                            .frame(width: 2)
                    }
            }
        }
    }
}
