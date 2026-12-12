import Core
import Foundation
import Store

public extension EntryModel {
    @MainActor
    final class Output {
        let input: Input
        let state: State
        let monthCache = Derived<MonthSummary>()
        let recentWalletsCache = Derived<[Entry.Kind: Wallet.ID]>()

        init(
            input: Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension EntryModel.Output {
    var isEditing: Bool {
        input.editingId != nil
    }

    var isLoaded: Bool {
        input.options != nil
    }

    var isChanged: Bool {
        input.baseline.map { $0 != snapshot } ?? false
    }

    var amount: Int {
        state.keypad.calculator.amount
    }

    var fee: Int {
        state.fields.type == .transfer ? state.keypad.feeCalculator.amount : 0
    }

    var refund: Int {
        state.fields.type == .expense ? state.keypad.refundCalculator.amount : 0
    }

    var ownAmount: Int {
        max(amount - refund, 0)
    }

    var showsRefund: Bool {
        state.fields.type == .expense && (refund > 0 || state.presented.screen.deck == .refund)
    }

    var offersRefund: Bool {
        state.fields.type == .expense && !showsRefund
    }

    var refundTitle: String {
        input.original?.refundDate == nil ? "戻る額" : "戻った額"
    }

    var refundText: String {
        refund > 0 ? "\(Yen.text(refund))（自分の分 \(Yen.text(ownAmount))）" : "なし"
    }

    var canSave: Bool {
        draft?.problems.isEmpty == true
    }

    var activeCalculator: AmountCalculator {
        state.keypad.active
    }

    var expressionText: String? {
        let calculator = activeCalculator

        if let note = calculator.taxNote {
            return "\(Self.number(note.base)) の税込み \(note.rate.rawValue)%"
        }

        guard calculator.hasOperation else {
            return nil
        }

        let parts = calculator.tokens.map { token in
            switch token {
            case let .number(number): Self.number(number)
            case let .operation(operation): operation.symbol
            }
        }

        return parts.joined(separator: " ")
    }
}

extension EntryModel.Output {
    var snapshot: EntryModel.Snapshot {
        EntryModel.Snapshot(
            type: state.fields.type,
            calculator: state.keypad.calculator,
            feeCalculator: state.keypad.feeCalculator,
            refundCalculator: state.keypad.refundCalculator,
            payment: state.payment,
            categoryId: state.category.id,
            tagId: state.category.tagId,
            memo: state.fields.memo,
            items: state.receipt.list,
            taxIncluded: state.receipt.taxIncluded
        )
    }

    var draft: EntryDraft? {
        guard let walletId = state.payment.walletId else {
            return nil
        }

        let templateId = input.allTemplates
            .first { $0.id == state.fields.filled.templateId && $0.type == state.fields.type }?
            .id

        let billMonth = billChoices.isEmpty ? nil : state.payment.billMonth

        return EntryDraft(
            type: state.fields.type,
            amount: amount,
            date: state.payment.date,
            categoryId: state.category.id,
            tagId: state.category.tagId,
            templateId: templateId,
            walletId: walletId,
            toWalletId: state.payment.toWalletId,
            memo: state.fields.memo,
            billMonth: billMonth,
            fee: fee,
            items: showsItems ? state.receipt.list : [],
            taxIncluded: state.receipt.taxIncluded,
            refundAmount: refund
        )
    }

    func label(for entry: Entry) -> String {
        let categories = categories(for: entry.type)

        return EntryChange.label(for: entry) { id in
            categories.first { $0.id == id }
        } wallet: { id in
            payment.wallet(id)
        }
    }
}

private extension EntryModel.Output {
    static let numberLocale = Locale(identifier: "ja_JP")

    static func number(_ value: Int) -> String {
        value.formatted(.number.locale(numberLocale))
    }
}
