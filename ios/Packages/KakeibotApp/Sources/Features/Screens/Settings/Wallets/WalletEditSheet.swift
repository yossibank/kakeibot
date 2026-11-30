import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct WalletEditSheet: View {
    @State var model: WalletEditModel
    @State var layout = Layout()

    @FocusState var focus: Field?

    @Environment(\.themeStyle.corner) var corner
    @Environment(\.colorScheme) var colorScheme

    let onSave: (Wallet) -> Void
    let onDelete: (Deletion) -> Void
    let onHide: () -> Void

    public init(
        model: WalletEditModel,
        onSave: @escaping (Wallet) -> Void = { _ in },
        onDelete: @escaping (Deletion) -> Void = { _ in },
        onHide: @escaping () -> Void = {}
    ) {
        _model = State(initialValue: model)

        self.onSave = onSave
        self.onDelete = onDelete
        self.onHide = onHide
    }

    public var body: some View {
        editorStack
            .iconEditorDrawer(
                model: model.state.submodels.icon,
                focus: $focus,
                textField: .text,
                below: layout.iconBottom
            )
            .errorBanner(model.state.notices.error)
            .deletionNotice(model.state.notices.valuationDeletion) { deletion in
                model.perform {
                    await $0.restore(deletion)
                }
            }
            .editSheet(
                model.flow,
                deleting: .deletingWallet(hasEntries: model.input.hasEntries),
                hiding: .hidingWallet(balance: model.input.balance),
                onHide: onHide,
                onDelete: onDelete,
                onSaved: onSave
            )
            .onChange(of: model.state.fields.kind) {
                focus = nil
            }
            .sheet(isPresented: Bindable(model.state).presented.paymentStep[.editing]) {
                closePayment()
            } content: {
                RecurringEditSheet(model: model.paymentModel())
            }
            .confirmation(
                isPresented: Bindable(model.state).presented.paymentStep[.asking],
                systemImage: "repeat",
                title: model.output.paymentQuestion,
                message: model.output.paymentQuestionNote,
                keepTitle: "あとで",
                confirmTitle: "決める",
                role: .suggestion,
                onKeep: model.finishAddedWallet
            ) {
                model.state.presented.paymentStep.show(.editing)
            }
            .task {
                await model.load()
            }
            .presentationSizing(.tallForm)
    }
}

extension WalletEditSheet {
    enum Field: Hashable {
        case name
        case text
    }

    struct Layout {
        var iconBottom: CGFloat = 0
    }

    enum Panel: Hashable {
        case payment
        case valuation
        case loanAmount
    }
}

extension WalletEditSheet {
    var title: String {
        model.flow.output.isEditing ? "口座を編集" : "口座を追加"
    }

    var paymentItems: [SettingsRowList<Panel>.Item] {
        [
            .init(
                panel: .payment,
                systemImage: "repeat",
                title: model.output.paymentTitle,
                value: model.output.paymentText,
                isEmpty: model.input.payment == nil
            )
        ]
    }

    var rowItems: [SettingsRowList<Panel>.Item] {
        let loan = model.output.showsLoanAmount ? [loanAmountItem] : []
        let payment = model.output.showsPayment ? paymentItems : []
        return payment + loan
    }

    var noteColor: Color {
        Color(hex: model.output.iconColor) ?? Palette.subtext
    }

    var content: some View {
        SettingsEditForm(showsSave: focus == nil) {
            SettingsPreviewSection(
                note: "アイコンの色は、枠と振り返りのグラフに使います",
                dot: noteColor
            ) {
                preview
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.frame(in: .global).maxY
            } action: { maxY in
                layout.iconBottom = maxY
            }

            SettingsField(
                "名前",
                text: Bindable(model.state).fields.name,
                focus: $focus,
                field: .name
            )

            SettingsFormCard {
                kindChooser

                balanceField
            }

            if model.output.showsValuation {
                valuationField
            }

            if !rowItems.isEmpty {
                SettingsDetailsSection {
                    SettingsRowList(items: rowItems) { panel in
                        open(panel)
                    }
                }
            }
        } save: {
            saveButton
        }
        .overlay(alignment: .top) {
            header
        }
        .contentShape(.rect)
        .onTapGesture {
            focus = nil
        }
        .backdrop()
    }

    var header: some View {
        SettingsEditHeader(
            isMenuOpen: Bindable(model.flow.state).presented.prompt[.menu],
            title: title,
            isEditing: model.flow.output.isEditing,
            isHidden: model.flow.output.isHidden,
            canDelete: !(model.flow.output.isHidden && model.input.hasEntries)
        ) {
            focus = nil
            model.flow.close()
        } onHide: {
            focus = nil
            model.flow.toggleHidden()
        } onDelete: {
            focus = nil
            model.flow.state.presented.prompt.show(.delete)
        }
        .padding(.horizontal, SettingsSpacing.side)
        .padding(.top, SettingsSpacing.top)
    }

    var saveButton: some View {
        PrimaryButton(model.flow.output.saveTitle) {
            save()
        }
        .disabled(!model.flow.output.canSave)
    }

    func open(_ panel: Panel) {
        switch panel {
        case .payment: model.state.presented.paymentStep.show(.editing)
        case .valuation: openValuation()
        case .loanAmount: openLoanAmount()
        }
    }

    func closePayment() {
        guard model.state.presented.addedWallet == nil else {
            model.finishAddedWallet()
            return
        }

        model.perform {
            await $0.loadPayment()
        }
    }

    func save() {
        focus = nil
        model.flow.save()
    }
}

private extension WalletEditSheet {
    var editorStack: some View {
        ZStack(alignment: .bottom) {
            content

            if model.state.presented.panel.isShowing(.amount) {
                amountDrawer(
                    "最初の残高",
                    calculator: model.state.submodels.calculator,
                    amount: model.output.initialBalance,
                    onPress: model.press,
                    onDismiss: closeAmount,
                    onDone: closeAmount
                )
            }

            if model.state.presented.panel.isShowing(.valuation) {
                amountDrawer(
                    "今の評価額",
                    calculator: model.state.submodels.valuation,
                    onPress: model.pressValuation,
                    onDismiss: closeValuation
                ) {
                    saveValuation()
                } button: {
                    PrimaryButton("評価額を保存") {
                        saveValuation()
                    }
                }
            }

            if model.state.presented.panel.isShowing(.loanAmount) {
                amountDrawer(
                    "最初に借りた額",
                    calculator: model.state.submodels.loanAmount,
                    onPress: model.pressLoanAmount,
                    onDismiss: closeLoanAmount,
                    onDone: closeLoanAmount
                )
            }
        }
        .animation(.snappy, value: model.state.presented.panel)
    }
}

extension WalletEditSheet: SettingsEditSheet {
    init(
        model: WalletEditModel,
        onDelete: @escaping (Deletion) -> Void,
        onHide: @escaping () -> Void
    ) {
        self.init(
            model: model,
            onSave: { _ in },
            onDelete: onDelete,
            onHide: onHide
        )
    }
}

#Preview {
    if let parts = ScreenParts.preview() {
        WalletEditSheet(model: WalletEditModel(parts: parts))
    }
}
