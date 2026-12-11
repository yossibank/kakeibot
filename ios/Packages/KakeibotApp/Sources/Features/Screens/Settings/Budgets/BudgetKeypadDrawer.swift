import Core
import DesignSystem
import FeatureModels
import SwiftUI

private struct BudgetKeypadDrawer: ViewModifier {
    let model: BudgetListModel

    func body(content: Content) -> some View {
        content
            .settingsDrawerLayer(item: model.state.presented.editing) {
                model.closeEditing()
            } drawer: { _ in
                drawer
            }
            .animation(.snappy, value: model.state.presented.editing)
            .confirmsDiscard(
                when: model.output.isChanged,
                isPresented: Bindable(model.state).presented.prompt[.discard]
            ) {
                model.cancelEditing()
            }
    }
}

private extension BudgetKeypadDrawer {
    var drawer: some View {
        SettingsDrawer(model.output.editingTitle, showsDone: false) {
            model.perform {
                await $0.finishEditing()
            }
        } content: {
            VStack(spacing: Spacing.m) {
                AmountText(
                    model.state.submodels.calculator.amount,
                    font: .size(.largeTitle, weight: .bold),
                    color: Palette.accentStrong
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText())
                .animation(.snappy, value: model.state.submodels.calculator.amount)

                if !model.output.suggestions.isEmpty {
                    suggestionRow
                }

                Keypad(calculator: model.state.submodels.calculator) {
                    model.perform {
                        await $0.finishEditing()
                    }
                } onKey: { key in
                    model.press(key)
                }

                PrimaryButton(model.output.saveTitle) {
                    model.perform {
                        await $0.save()
                    }
                }
                .disabled(!model.output.canSave)

                if model.output.editingAmount != nil {
                    Button {
                        model.perform {
                            await $0.clear()
                        }
                    } label: {
                        Text("予算をなくす")
                            .textFont(.footnote)
                            .foregroundStyle(Palette.negative)
                            .padding(.horizontal, Spacing.l)
                            .frame(minHeight: 44)
                            .contentShape(.rect)
                    }
                }
            }
        }
    }

    var suggestionRow: some View {
        HStack(spacing: Spacing.s) {
            ForEach(model.output.suggestions, id: \.self) { suggestion in
                suggestionChip(suggestion)
            }
        }
        .frame(maxWidth: .infinity)
    }

    func suggestionChip(_ suggestion: BudgetListModel.Suggestion) -> some View {
        ChipButton(
            isSelected: model.state.submodels.calculator.amount == suggestion.amount,
            width: .fill
        ) {
            model.choose(suggestion)
        } content: {
            VStack(spacing: 0) {
                Text(suggestion.title)
                    .textFont(.caption2)
                    .foregroundStyle(Palette.subtext)

                AmountText(suggestion.amount, font: .size(.caption2))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.vertical, Spacing.xs)
        }
    }
}

extension View {
    func budgetKeypad(_ model: BudgetListModel) -> some View {
        modifier(BudgetKeypadDrawer(model: model))
    }
}
