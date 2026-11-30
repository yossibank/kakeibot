import Core

public extension WalletEditModel {
    @MainActor
    final class Output {
        let input: Input
        let state: State

        init(
            input: Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension WalletEditModel.Output {
    var iconColor: String {
        state.submodels.icon.state.fields.color
    }

    var initialBalance: Int {
        state.isNegative ? -state.submodels.calculator.amount : state.submodels.calculator.amount
    }

    var draft: WalletDraft {
        let loan = state.submodels.loanAmount.amount > 0 ? state.submodels.loanAmount.amount : nil

        return WalletDraft(
            kind: state.fields.kind,
            name: state.fields.name,
            mark: state.submodels.icon.mark,
            color: state.submodels.icon.state.fields.color,
            initialBalance: initialBalance,
            loanAmount: loan,
            recordedKind: input.recordedKind,
            hasValuations: input.hasValuations
        )
    }

    var showsPayment: Bool {
        isEditing && (state.fields.kind == .card || state.fields.kind == .loan)
    }

    var showsValuation: Bool {
        isEditing && state.fields.kind == .investment
    }

    var showsLoanAmount: Bool {
        state.fields.kind == .loan
    }

    var balanceText: String {
        Yen.text(initialBalance)
    }

    var loanAmountText: String {
        state.submodels.loanAmount.amount > 0 ? Yen.text(state.submodels.loanAmount.amount) : "未入力"
    }

    var repaidText: String? {
        let borrowed = state.submodels.loanAmount.amount

        guard borrowed > 0, isEditing || state.submodels.calculator.amount > 0 else {
            return nil
        }

        let repaid = Wallet.repaid(
            borrowed: borrowed,
            balance: isEditing ? input.balance : initialBalance
        )

        let percent = Percent.floor(repaid, of: borrowed)

        return "\(Yen.text(repaid)) 返済済み（\(percent)%）"
    }

    var paymentTitle: String {
        state.fields.kind == .loan ? "毎月の返済" : "締め日と引き落とし"
    }

    var asksPayment: Bool {
        state.fields.kind.isDebt
    }

    var paymentQuestion: String {
        state.fields.kind == .loan ? "毎月の返済も決めますか" : "締め日と引き落としも決めますか"
    }

    var paymentQuestionNote: String {
        state.fields.kind == .loan ? "固定費として、返済の日と額を決められます" : "締め日までの利用分を、引き落とし日に銀行から振り替えます"
    }

    var paymentText: String {
        guard let payment = input.payment else {
            return "決めていません"
        }

        let schedule = RecurringText.schedule(
            payment.frequency,
            month: payment.month ?? payment.startDate.month,
            day: payment.day
        )

        let closing = payment.closingDay.map(RecurringText.closingNote)
        let amount = payment.amount > 0 ? Yen.text(payment.amount) : nil
        let detail = closing ?? amount

        return [schedule, detail].compactMap(\.self).joined(separator: "・")
    }
}

extension WalletEditModel.Output {
    var isEditing: Bool {
        input.editingId != nil
    }
}
