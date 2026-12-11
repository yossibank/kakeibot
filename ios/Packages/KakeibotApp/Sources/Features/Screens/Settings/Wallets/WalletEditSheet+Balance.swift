import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension WalletEditSheet {
    var loanAmountItem: SettingsRowList<Panel>.Item {
        .init(
            panel: .loanAmount,
            systemImage: "yensign.circle",
            title: "最初に借りた額",
            value: model.output.loanAmountText,
            detail: model.output.repaidText,
            isEmpty: model.state.submodels.loanAmount.amount == 0,
            isAmount: true
        )
    }

    var balanceHint: String {
        switch model.state.fields.kind {
        case .card: "まだ引き落とされていない額を、\n「払う・返す分」で入れます。"
        case .loan: "まだ返していない額を、\n「払う・返す分」で入れます。"
        default: "記録を始める前の、いまの残高を入れます。\nカードの未払いや借入は「払う・返す分」です。"
        }
    }

    var signColor: Color {
        model.state.isNegative ? Palette.negative : Palette.accentStrong
    }

    var amountStroke: Color {
        model.state.presented.panel.isShowing(.amount) ? signColor : signColor.opacity(.muted)
    }

    var balanceField: some View {
        SettingsFormSection("最初の残高") {
            HStack(spacing: Spacing.s) {
                signButton(isNegative: false)
                signButton(isNegative: true)
            }

            Button {
                openAmount()
            } label: {
                HStack(spacing: Spacing.s) {
                    Text(model.output.balanceText)
                        .displayFont(.title3)
                        .monospacedDigit()
                        .foregroundStyle(signColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)

                    Spacer(minLength: 8)

                    EditBadge()
                }
                .padding(.leading, Spacing.l)
                .padding(.trailing, Spacing.m)
                .frame(height: 46)
                .background(Palette.field, in: .rect(cornerRadius: corner.radius(Radius.l)))
                .overlay {
                    RoundedRectangle(cornerRadius: corner.radius(Radius.l))
                        .stroke(amountStroke, lineWidth: 1)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)

            SettingsNote(balanceHint)
                .contentTransition(.opacity)
                .animation(.snappy, value: model.state.fields.kind)
        }
    }

    func amountDrawer(
        _ title: String,
        calculator: AmountCalculator,
        amount: Int? = nil,
        onPress: @escaping (AmountCalculator.Key) -> Void,
        onDismiss: @escaping () -> Void,
        onDone: @escaping () -> Void
    ) -> some View {
        amountDrawer(
            title,
            calculator: calculator,
            amount: amount,
            onPress: onPress,
            onDismiss: onDismiss,
            onDone: onDone
        ) {
            EmptyView()
        }
    }

    func amountDrawer(
        _ title: String,
        calculator: AmountCalculator,
        amount: Int? = nil,
        onPress: @escaping (AmountCalculator.Key) -> Void,
        onDismiss: @escaping () -> Void,
        onDone: @escaping () -> Void,
        @ViewBuilder button: () -> some View
    ) -> some View {
        Group {
            Scrim(.drawer)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }
                .transition(.opacity)
                .zIndex(1)

            SettingsDrawer(title, showsDone: false) {
                onDone()
            } content: {
                VStack(spacing: Spacing.m) {
                    SettingsKeypadAmount(amount ?? calculator.amount)

                    Keypad(calculator: calculator) {
                        onDone()
                    } onKey: { key in
                        onPress(key)
                    }

                    button()
                }
            }
            .transition(.settingsDrawer)
            .zIndex(1)
        }
    }

    func signButton(isNegative: Bool) -> some View {
        let isSelected = model.state.isNegative == isNegative
        let tint = isNegative ? Palette.negative : Palette.accent
        let color = isSelected ? tint : Palette.subtext
        let strength = colorScheme == .light ? 0.5 : 1
        let fill = isSelected ? tint.opacity(.subtle).opacity(strength) : Color.clear
        let stroke = isSelected ? tint : Palette.accent.opacity(.soft)
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.l))

        return Button {
            withAnimation(.snappy) {
                model.setNegative(isNegative)
            }
        } label: {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: isNegative ? "minus.circle.fill" : "plus.circle.fill")
                        .sansFont(.footnote)

                    Text(isNegative ? "払う・返す分" : "お金がある")
                        .textFont(.footnote, weight: .semibold)
                }

                Text(isNegative ? "未払い・借入" : "残高・貯金")
                    .textFont(.caption2)
                    .foregroundStyle(isSelected ? tint : Palette.hint)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(color)
            .padding(.horizontal, Spacing.m)
            .padding(.vertical, Spacing.s)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(fill, in: shape)
            .overlay {
                shape
                    .stroke(stroke, lineWidth: isSelected ? 1.5 : 1)
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .haptic(.selection, trigger: isSelected)
    }

    func openAmount() {
        focus = nil
        show(.amount)
    }

    func closeAmount() {
        show(nil)
    }

    func openLoanAmount() {
        focus = nil
        show(.loanAmount)
    }

    func closeLoanAmount() {
        show(nil)
    }

    func show(_ drawer: WalletEditModel.Drawer?) {
        withAnimation(.snappy) {
            if let drawer {
                model.state.presented.panel.show(drawer)
            } else {
                model.state.presented.panel.closeAll()
            }
        }
    }
}
