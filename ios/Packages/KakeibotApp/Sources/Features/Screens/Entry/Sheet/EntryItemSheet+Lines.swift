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

    var liveLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    if items.output.isReduced(draft.lineItem) {
                        reducedMark
                    }

                    liveName

                    if draft.isDiscount {
                        EntryReceiptDiscountBadge()
                    }
                }

                if let quantity = EntryModel.quantityText(for: draft.lineItem) {
                    Text(quantity)
                        .textFont(.caption)
                        .monospacedDigit()
                        .foregroundStyle(Palette.subtext)
                }
            }

            EntryReceiptLeader()

            liveAmount
                .layoutPriority(1)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background {
            Rectangle()
                .fill(Palette.lit.opacity(.subtle))
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(Palette.accent)
                        .frame(width: 3)
                }
        }
        .padding(.horizontal, -8)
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
                .layoutPriority(1)

                if isAdded {
                    Image(systemName: "checkmark.circle.fill")
                        .sansFont(.body, weight: .semibold)
                        .foregroundStyle(Palette.accent)
                        .transition(.scale.combined(with: .opacity))
                }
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
                restore()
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

private extension EntryItemSheet {
    @ViewBuilder
    var liveName: some View {
        if isNaming {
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
            .activeSlot(true)
        } else {
            Button {
                items.showName()
            } label: {
                Text(draft.trimmedName)
                    .textFont(.subheadline, weight: .semibold)
                    .foregroundStyle(draft.isDiscount ? Palette.rose : Palette.text)
                    .lineLimit(1)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }

    var liveAmount: some View {
        Group {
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
        .activeSlot(!isNaming)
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

private extension EntryItemSheet {
    var isNaming: Bool {
        items.state.presented.step == .name
    }
}

private extension View {
    func activeSlot(_ isActive: Bool) -> some View {
        padding(.bottom, 2)
            .overlay(alignment: .bottom) {
                if isActive {
                    Rectangle()
                        .fill(Palette.accent)
                        .frame(height: 2)
                }
            }
    }
}
