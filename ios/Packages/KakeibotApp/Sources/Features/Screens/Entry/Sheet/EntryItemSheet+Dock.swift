import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var dock: some View {
        VStack(spacing: 8) {
            if items.output.isNaming, !suggestions.isEmpty {
                suggestionRow
                    .frame(height: Self.contextHeight)
                    .transition(.opacity)
            }

            HStack(spacing: 8) {
                HStack(spacing: 0) {
                    nameSlot

                    seam

                    amountSlot
                }
                .padding(4)
                .background(Palette.faint, in: trackShape)
                .overlay {
                    trackShape
                        .strokeBorder(Palette.outline, lineWidth: 0.75)
                }
                .overlay {
                    trackShape
                        .inset(by: 2.5)
                        .strokeBorder(Palette.hairline, lineWidth: 0.75)
                }

                goButton
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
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
                .textFont(.body, weight: .bold)
                .foregroundStyle(Palette.text)
                .tint(Palette.accent)
                .submitLabel(.next)
                .focused($focus, equals: .name)
                .onSubmit {
                    showAmount()
                }
            } else {
                Text(draft.trimmedName)
                    .textFont(.body, weight: .bold)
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
                        font: .style(.headline, weight: .bold),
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
            VStack(spacing: 4) {
                Image(systemName: isNaming ? "arrow.right" : "plus")
                    .sansFont(.small, weight: .bold)
                    .frame(width: 24, height: 24)
                    .background(
                        Color.black.opacity(isEnabled ? Emphasis.subtle.rawValue : 0),
                        in: .circle
                    )
                    .overlay {
                        Circle()
                            .strokeBorder(Color.white.opacity(isEnabled
                                    ? Emphasis.muted.rawValue
                                    : 0), lineWidth: 0.75)
                    }

                Text(isNaming ? "次へ" : items.output.submitTitle)
                    .textFont(.caption, weight: .bold)
                    .tracking(2)
            }
            .frame(width: Self.goWidth)
            .frame(minHeight: Self.slotHeight + 8)
            .goldBackground(in: trackShape)
            .overlay {
                trackShape
                    .inset(by: 3)
                    .strokeBorder(
                        Color.white.opacity(isEnabled ? Emphasis.muted.rawValue : 0),
                        lineWidth: 0.75
                    )
            }
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }

    var seam: some View {
        Path { path in
            path.move(to: CGPoint(x: 0.5, y: 0))
            path.addLine(to: CGPoint(x: 0.5, y: Self.slotHeight - 16))
        }
        .stroke(Palette.outline, style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [1, 4]))
        .frame(width: 1, height: Self.slotHeight - 16)
        .padding(.horizontal, 4)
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
        .frame(height: Self.priceHeight)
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
                        .padding(.horizontal, 16)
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
        .padding(4)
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

    var keypad: some View {
        CompactKeypad(
            accessories: [
                Keypad.Accessory("値引", isActive: draft.isDiscount) {
                    items.toggleDiscount()
                }
            ],
            keyHeight: CompactKeypad.keyHeight(filling: keypadHeight)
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
                    .displayFont(style: .caption2, weight: .bold)
                    .foregroundStyle(isActive ? Palette.backgroundBottom : Palette.subtext)
                    .frame(width: 18, height: 18)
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
                    .tracking(3)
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
                            .fill(Self.slotWash)
                    }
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
                .frame(width: 40, height: Self.priceHeight)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}

private extension EntryItemSheet {
    static let taxRates: [EntryItem.TaxRate?] = [nil, .reduced, .standard]

    static let goWidth: CGFloat = 72

    static var slotWash: LinearGradient {
        LinearGradient(
            colors: [Palette.lit.opacity(.soft), Palette.lit.opacity(0)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    var trackShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(16))
    }

    var innerShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(8))
    }

    var keypadHeight: CGFloat {
        amountPadHeight - Self.padBottom - Self.priceHeight - Self.priceGap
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
