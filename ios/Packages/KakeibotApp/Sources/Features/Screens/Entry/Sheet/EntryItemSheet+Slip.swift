import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var addBar: some View {
        PrimaryButton("＋ 品目を追加") {
            startAdding()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }

    var slip: some View {
        VStack(spacing: 12) {
            slipHeader

            if items.state.presented.step == .name {
                nameStep
            } else {
                amountStep
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
        .fixedSize(horizontal: false, vertical: true)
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
        withAnimation(.snappy) {
            items.remove(index, from: model)
        }
    }

    func restore() {
        withAnimation(.snappy) {
            items.restore(in: model)
        }
    }
}

private extension EntryItemSheet {
    var slipHeader: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                if let title = items.output.editingTitle {
                    SectionTitle(title)
                }

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("小計")
                        .textFont(.caption)
                        .foregroundStyle(Palette.subtext)

                    AmountText(
                        items.output.liveSubtotal,
                        font: .size(.headline, weight: .bold),
                        color: Palette.text
                    )

                    Text("\(items.output.liveCount)点")
                        .textFont(.caption)
                        .monospacedDigit()
                        .foregroundStyle(Palette.subtext)
                }
            }

            Spacer()

            if let editing = draft.editing {
                RingButton(systemImage: "trash", style: .destructive) {
                    remove(editing.index)
                }
            }

            RingButton(systemImage: "xmark") {
                closeSlip()
            }
        }
    }

    var nameStep: some View {
        VStack(spacing: 12) {
            if !suggestions.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(suggestions, id: \.self) { suggestion in
                            ChipButton {
                                items.choose(suggestion)
                            } content: {
                                Text(suggestion)
                                    .sharedTextScale()
                            }
                        }
                    }
                    .sharesTextScale(id: suggestions)
                }
                .scrollIndicators(.hidden)
            }

            PrimaryButton("次へ　単価と数量") {
                items.showAmount()
            }
            .disabled(draft.trimmedName.isEmpty)
        }
    }

    var amountStep: some View {
        VStack(spacing: 8) {
            EntryItemPriceLine(
                draft: draft,
                onSelect: { items.select($0) },
                onQuantity: { items.changeQuantity(by: $0) }
            )

            CompactKeypad(
                accessories: accessories,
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
    }
}

private extension EntryItemSheet {
    var accessories: [Keypad.Accessory] {
        [
            Keypad.Accessory("値引", isActive: draft.isDiscount) {
                items.toggleDiscount()
            },
            Keypad.Accessory(items.output.taxTitle, isActive: draft.taxRate != nil) {
                items.cycleTaxRate()
            }
        ]
    }

    var suggestions: [String] {
        model.output.itemNameSuggestions(for: draft.name)
    }

    func submit() {
        guard items.output.canSubmit else {
            return
        }

        if draft.editing != nil {
            items.update(in: model)
            closeSlip()
        } else {
            withAnimation(.snappy) {
                items.submit(in: model)
            }
        }
    }

    func closeSlip() {
        focus = nil

        guard
            let geometry = layout.scrollGeometry,
            geometry.contentOffset.y > settledOffset(of: geometry) + 1
        else {
            withAnimation(.snappy) {
                items.close()
            }

            return
        }

        withAnimation(.smooth(duration: 0.35)) {
            layout.scrollPosition.scrollTo(y: settledOffset(of: geometry))
        } completion: {
            withAnimation(.snappy) {
                items.close()
            }
        }
    }

    func settledOffset(of geometry: ScrollGeometry) -> CGFloat {
        let insets = geometry.contentInsets
        let grownHeight = geometry.containerSize.height + layout.slipHeight - layout.barHeight
        let maxOffset = geometry.contentSize.height + insets.bottom - grownHeight
        return max(-insets.top, maxOffset)
    }
}
