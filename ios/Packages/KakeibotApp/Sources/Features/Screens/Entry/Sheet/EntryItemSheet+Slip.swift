import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    @ViewBuilder
    var bottomBar: some View {
        if items.output.isEmpty {
            PrimaryButton("＋ 品目を追加") {
                startAdding()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        } else {
            HStack(spacing: 12) {
                if isWriteInHidden {
                    addButton
                }

                PrimaryButton("完了") {
                    dismiss()
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
    }

    var slip: some View {
        VStack(spacing: 0) {
            if draft.editing == nil {
                stepRail
                    .padding(.top, 8)
            }

            HStack(spacing: 8) {
                closeMark

                switch items.state.presented.step {
                case .store: storeStrip
                case .name: nameStrip
                case .amount: amountStrip
                }
            }
            .frame(height: Self.stripHeight)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Group {
                if items.output.usesKeyboard {
                    keyboardCall
                } else {
                    keypad
                }
            }
            .padding(.horizontal, 16)
            .frame(height: padHeight, alignment: .top)
        }
        .background {
            UnevenRoundedRectangle(
                topLeadingRadius: corner.radius(20),
                topTrailingRadius: corner.radius(20)
            )
            .fill(Palette.paper)
            .shadow(color: Palette.shadow.opacity(0.5), radius: 14, y: -3)
            .ignoresSafeArea(edges: .bottom)
        }
    }

    func startAdding() {
        focus = nil

        withAnimation(.snappy) {
            items.startAdding(in: model)
        } completion: {
            items.scrollToLive()
        }
    }

    func edit(_ index: Int) {
        focus = nil

        withAnimation(.snappy) {
            items.edit(index, in: model)
        } completion: {
            items.scrollToLive()
        }
    }

    func remove(_ index: Int) {
        guard !items.output.isStriking else {
            return
        }

        guard !(isInputting && draft.isEditing(index)) else {
            withAnimation(.snappy) {
                items.remove(index, from: model)
            }

            return
        }

        withAnimation(.easeOut(duration: Self.strikeDuration)) {
            items.strike(index, in: model)
        } completion: {
            withAnimation(.snappy) {
                items.remove(index, from: model)
            }
        }
    }

    func restore() {
        withAnimation(.snappy) {
            items.restoreLast(in: model)
        }
    }

    func closeSlip() {
        focus = nil

        withAnimation(.snappy) {
            items.close()
        }
    }
}

private extension EntryItemSheet {
    var keypad: some View {
        CompactKeypad(
            accessories: accessories,
            keyHeight: CompactKeypad.keyHeight(filling: padHeight - Self.padBottom),
            submit: CompactKeypad.Submit(
                items.output.submitTitle,
                isEnabled: items.output.canSubmit
            ) {
                submit()
            }
        ) { key in
            items.press(key)
        }
    }

    var addButton: some View {
        Button {
            startAdding()
        } label: {
            Label("品目", systemImage: "plus")
                .textFont(.body, weight: .bold)
                .foregroundStyle(Palette.accentStrong)
                .padding(.horizontal, 24)
                .frame(minHeight: 56)
                .overlay {
                    Capsule()
                        .strokeBorder(Palette.outline, lineWidth: 1)
                }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }

    var nameStrip: some View {
        HStack(spacing: 12) {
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

            stepButton
        }
    }

    var stepButton: some View {
        Button {
            if items.output.canFinish {
                dismiss()
            } else {
                showAmount()
            }
        } label: {
            HStack(spacing: 4) {
                Text(items.output.stepTitle)
                    .textFont(.subheadline, weight: .bold)

                Image(systemName: items.output.canFinish ? "checkmark" : "arrow.right")
                    .sansFont(.small, weight: .bold)
            }
            .padding(.horizontal, 20)
            .frame(minHeight: Self.stripHeight)
            .goldBackground()
        }
        .buttonStyle(.plain)
        .disabled(!items.output.canFinish && !items.output.canShowAmount)
    }

    var amountStrip: some View {
        HStack(spacing: 8) {
            EntryItemPriceLine(
                draft: draft,
                onSelect: { items.select($0) },
                onQuantity: { items.changeQuantity(by: $0) }
            )

            if let editing = draft.editing {
                RingButton(systemImage: "trash", style: .destructive) {
                    remove(editing.index)
                }
            }
        }
    }
}

private extension EntryItemSheet {
    var accessories: [Keypad.Accessory] {
        [
            Keypad.Accessory("値引", isActive: draft.isDiscount) {
                items.toggleDiscount()
            }
        ]
    }

    var suggestions: [String] {
        model.output.itemNameSuggestions(for: draft.name)
    }

    func showAmount() {
        withAnimation(.snappy) {
            items.showAmount()
        }
    }

    func choose(_ suggestion: String) {
        withAnimation(.snappy) {
            items.choose(suggestion)
        }
    }

    func submit() {
        guard items.output.canSubmit else {
            return
        }

        let isEditing = draft.editing != nil

        withAnimation(.snappy) {
            items.submit(in: model)

            if isEditing {
                items.close()
            }
        }
    }
}
