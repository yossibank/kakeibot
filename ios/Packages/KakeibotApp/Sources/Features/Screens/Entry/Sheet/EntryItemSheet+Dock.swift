import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var dock: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                HStack(spacing: 0) {
                    nameSlot

                    Image(systemName: "chevron.compact.right")
                        .sansFont(.body, weight: .light)
                        .foregroundStyle(Palette.outline)
                        .frame(width: 16)

                    amountSlot
                }
                .padding(4)
                .background(Palette.faint, in: trackShape)
                .overlay {
                    trackShape
                        .strokeBorder(Palette.hairline, lineWidth: 1)
                }

                goButton
            }

            Group {
                if items.output.isNaming {
                    suggestionRow
                } else {
                    priceRow
                }
            }
            .frame(height: Self.contextHeight)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
        .background {
            UnevenRoundedRectangle(
                topLeadingRadius: corner.radius(24),
                topTrailingRadius: corner.radius(24)
            )
            .fill(Palette.paper)
            .shadow(color: Palette.shadow.opacity(0.5), radius: 14, y: -3)
        }
        .overlay(alignment: .top) {
            Capsule()
                .fill(Palette.gold)
                .frame(width: 44, height: 3)
                .padding(.top, 8)
        }
    }

    var nameSlot: some View {
        slot(1, "品名", isActive: items.output.isNaming) {
            if items.output.isNaming {
                TextField(
                    "品名",
                    text: Bindable(items.state).fields.draft.name,
                    prompt: Text("品名を入れる").foregroundStyle(Palette.hint)
                )
                .textFont(.subheadline, weight: .bold)
                .foregroundStyle(Palette.text)
                .tint(Palette.accent)
                .submitLabel(.next)
                .focused($focus, equals: .name)
                .onSubmit {
                    showAmount()
                }
            } else {
                Text(draft.trimmedName)
                    .textFont(.subheadline, weight: .bold)
                    .foregroundStyle(draft.isDiscount ? Palette.rose : Palette.text)
                    .lineLimit(1)
            }
        }
        .onTapGesture {
            showName()
        }
    }

    var amountSlot: some View {
        slot(2, "金額", isActive: !items.output.isNaming) {
            if draft.hasPrice {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    AmountText(
                        draft.unit.amount,
                        font: .style(.subheadline, weight: .bold),
                        color: draft.isDiscount ? Palette.rose : Palette.text
                    )
                    .contentTransition(.numericText())

                    Text("× \(draft.quantityValue)")
                        .textFont(.caption)
                        .monospacedDigit()
                        .foregroundStyle(Palette.subtext)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            } else {
                Capsule()
                    .fill(Palette.outline)
                    .frame(width: 36, height: 2)
                    .frame(height: 18)
            }
        }
        .onTapGesture {
            items.select(.unit)
            showAmount()
        }
    }

    var goButton: some View {
        let isNaming = items.output.isNaming
        let isEnabled = isNaming ? items.output.canShowAmount : items.output.canSubmit

        return Button {
            if isNaming {
                showAmount()
            } else {
                submit()
            }
        } label: {
            HStack(spacing: 4) {
                Text(isNaming ? "次へ" : items.output.submitTitle)
                    .textFont(.subheadline, weight: .bold)

                Image(systemName: isNaming ? "arrow.right" : "arrow.up")
                    .sansFont(.small, weight: .bold)
            }
            .padding(.horizontal, 20)
            .frame(minHeight: Self.slotHeight + 8)
            .goldBackground()
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }

    var suggestionRow: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(suggestions, id: \.self) { suggestion in
                    ChipButton {
                        choose(suggestion)
                    } content: {
                        Text(suggestion)
                            .sharedTextScale()
                    }
                }
            }
            .sharesTextScale(id: suggestions)
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity, alignment: .leading)
        .sideFade(edges: .trailing)
    }

    var priceRow: some View {
        HStack(spacing: 8) {
            taxChoice

            Spacer(minLength: 0)

            quantityStepper

            if let editing = draft.editing {
                RingButton(systemImage: "trash", style: .destructive, size: .small) {
                    remove(editing.index)
                }
            }
        }
    }

    var taxChoice: some View {
        HStack(spacing: 2) {
            ForEach(Self.taxRates, id: \.self) { rate in
                let isSelected = rate == draft.taxRate

                Button {
                    items.setTaxRate(rate)
                } label: {
                    Text(Self.taxTitle(of: rate))
                        .textFont(.caption, weight: .medium)
                        .monospacedDigit()
                        .foregroundStyle(isSelected ? Palette.accentStrong : Palette.subtext)
                        .padding(.horizontal, 12)
                        .frame(height: Self.contextHeight - 8)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(Palette.lit.opacity(.soft))
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .overlay {
            Capsule()
                .strokeBorder(Palette.outline, lineWidth: 0.75)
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
                    .frame(minWidth: 28, minHeight: Self.contextHeight - 4)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)

            stepButton("plus", step: 1, isEnabled: true)
        }
        .background {
            if draft.target == .quantity {
                Capsule()
                    .fill(Palette.lit.opacity(.subtle))
            }
        }
        .overlay {
            Capsule()
                .strokeBorder(
                    draft.target == .quantity ? Palette.accent : Palette.outline,
                    lineWidth: 0.75
                )
        }
    }

    var keypad: some View {
        CompactKeypad(
            accessories: [
                Keypad.Accessory("値引", isActive: draft.isDiscount) {
                    items.toggleDiscount()
                }
            ],
            keyHeight: CompactKeypad.keyHeight(filling: padHeight - Self.padBottom)
        ) { key in
            items.press(key)
        }
    }

    func slot(
        _ number: Int,
        _ title: String,
        isActive: Bool,
        @ViewBuilder value: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text("\(number)")
                    .sansFont(.micro, weight: .bold)
                    .foregroundStyle(isActive ? Palette.backgroundBottom : Palette.subtext)
                    .frame(width: 16, height: 16)
                    .background {
                        if isActive {
                            Circle()
                                .fill(Palette.gold)
                        } else {
                            Circle()
                                .strokeBorder(Palette.outline, lineWidth: 0.75)
                        }
                    }

                Text(title)
                    .textFont(.caption2, weight: .semibold)
                    .tracking(1)
                    .foregroundStyle(isActive ? Palette.accent : Palette.subtext)
            }

            value()
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, minHeight: Self.slotHeight, alignment: .leading)
        .background {
            if isActive {
                slotShape
                    .fill(Palette.card)
                    .overlay {
                        slotShape
                            .strokeBorder(Palette.gold, lineWidth: 1)
                    }
                    .glow(Palette.glow, radius: 8, y: 2)
            }
        }
        .contentShape(.rect)
        .animation(.snappy, value: isActive)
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
                .frame(width: 32, height: Self.contextHeight - 4)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}

private extension EntryItemSheet {
    static let taxRates: [EntryItem.TaxRate?] = [nil, .reduced, .standard]

    var trackShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(16))
    }

    var slotShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(12))
    }

    var suggestions: [String] {
        model.output.itemNameSuggestions(for: draft.name)
    }

    static func taxTitle(of rate: EntryItem.TaxRate?) -> String {
        switch rate {
        case nil: "税込"
        case .reduced: "8%"
        case .standard: "10%"
        }
    }
}
