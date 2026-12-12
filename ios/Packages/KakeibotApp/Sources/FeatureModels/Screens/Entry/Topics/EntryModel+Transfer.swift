import Core
import Foundation
import Store

public extension EntryModel {
    static let destinationTitle = "振替先"

    func payOffLoan() {
        guard let loanRemaining = output.loanRemaining else {
            return
        }

        state.keypad.setAmount(loanRemaining)
    }

    func applyRoute(_ route: EntryPaymentModel.TransferRoute) {
        setWallet(route.walletId)
        setDestination(route.toWalletId)
    }

    func applyTransfer(_ entry: Entry) {
        setWallet(entry.walletId)
        setDestination(entry.toWalletId)
        state.keypad.setAmount(entry.amount)
        state.keypad.setFee(output.payment.fee(of: entry))
    }

    func swapWallets() {
        let source = state.payment.walletId
        setWallet(state.payment.toWalletId)
        setDestination(source)
    }
}

extension EntryModel {
    func chooseDestination() {
        let walletId = state.payment.walletId
        let toWalletId = state.payment.toWalletId

        guard toWalletId == nil || toWalletId == walletId else {
            return
        }

        setDestination(output.payment.wallets.first { $0.id != walletId }?.id)
    }
}

public extension EntryModel.Output {
    var isOverSourceBalance: Bool {
        guard
            state.fields.type == .transfer,
            amount > 0,
            let balance = payment.wallet(state.payment.walletId).flatMap(payment.balance(of:))
        else {
            return false
        }

        return amount + fee > balance
    }

    var loanRemaining: Int? {
        guard
            state.fields.type == .transfer,
            let wallet = payment.wallet(state.payment.toWalletId),
            wallet.kind == .loan,
            let balance = payment.balance(of: wallet),
            balance < 0
        else {
            return nil
        }

        return -balance
    }

    func afterLine(
        of wallet: Wallet,
        isSource: Bool
    ) -> EntryPaymentModel.BalanceLine? {
        guard
            state.fields.type == .transfer,
            amount > 0,
            let balance = payment.balance(of: wallet)
        else {
            return nil
        }

        let after = isSource ? balance - amount - fee : balance + amount
        let shown = wallet.kind.role == .loan ? max(-after, 0) : after

        return EntryPaymentModel.BalanceLine(
            title: payment.afterTitle(of: wallet, isSource: isSource),
            amount: shown
        )
    }
}
