import Core
import Foundation
import Store

public extension RecurringEditModel {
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

public extension RecurringEditModel.Output {
    var amount: Int {
        state.submodels.amount.amount
    }

    var walletTitle: String {
        state.fields.type.walletTitle
    }

    var draft: RecurringDraft {
        let schedule = state.fields.schedule
        let closing = canUseClosingDay ? schedule.closingDay : nil
        let transferFee = state.fields.type == .transfer ? fee : 0

        return RecurringDraft(
            type: state.fields.type,
            amount: amount,
            categoryId: state.fields.categoryId,
            walletId: state.fields.walletId,
            toWalletId: state.fields.toWalletId,
            memo: state.fields.memo,
            frequency: schedule.frequency,
            month: schedule.month,
            day: schedule.day,
            holidayShift: schedule.holidayShift,
            closingDay: closing,
            fee: transferFee,
            finalAmount: finalAmount ?? 0,
            billShift: billRecurring == nil ? 0 : state.fields.billShift,
            startDate: schedule.startDate,
            endDate: scheduledEndDate,
            remindDaysBefore: schedule.remindDaysBefore
        )
    }

    var billRecurring: Recurring? {
        state.fields.type == .transfer
            ? nil
            : input.cardBills.cardBill(paidBy: state.fields.walletId)
    }

    var billDates: [LocalDate] {
        guard
            let bill = billRecurring,
            let next = previewRow.next
        else {
            return []
        }

        return bill.billDates(for: next, count: Recurring.billChoiceCount)
    }

    var canUseClosingDay: Bool {
        state.fields.type == .transfer && selectedDestination?.kind == .card
    }

    var fee: Int {
        state.submodels.fee.amount
    }

    var isCardBill: Bool {
        canUseClosingDay && state.fields.schedule.closingDay != nil
    }

    var isLoanRepayment: Bool {
        state.fields.type == .transfer && selectedDestination?.kind == .loan
    }

    var isNotificationDenied: Bool {
        state.fields.schedule.remindDaysBefore != nil && input.authorization == .denied
    }

    var categories: [EntryCategory] {
        input.options?.categories(of: state.fields.type) ?? []
    }

    var wallets: [Wallet] {
        input.options?.wallets ?? []
    }

    var selectedCategory: EntryCategory? {
        categories.first { $0.id == state.fields.categoryId }
    }

    var selectedWallet: Wallet? {
        wallets.first { $0.id == state.fields.walletId }
    }

    var selectedDestination: Wallet? {
        wallets.first { $0.id == state.fields.toWalletId }
    }

    var previewRow: RecurringListModel.Row {
        let schedule = state.fields.schedule
        let type = state.fields.type

        let text = RecurringText.schedule(
            schedule.frequency,
            month: schedule.month,
            day: schedule.day
        )

        let holiday = RecurringText.holidayNote(schedule.holidayShift)
        let detail = [text, holiday].rowDetail ?? text
        let closing = canUseClosingDay ? schedule.closingDay.map(RecurringText.closingNote) : nil
        let name = state.fields.memo.trimmingCharacters(in: .whitespaces)
        let destination = type == .transfer ? selectedDestination?.name : nil
        let place = [selectedWallet?.name, destination].compactMap(\.self).joined(separator: " → ")
        let rowPlace = place.isEmpty ? nil : place
        let wallet = state.fields.walletId ?? Wallet.ID()
        let rowAmount = isCardBill ? nil : amount

        let title = name.isEmpty
            ? selectedCategory?.name ?? RecurringListModel.title(of: type)
            : name

        let icon = type == .transfer
            ? selectedWallet.flatMap(icon(for:))
            : selectedCategory.flatMap(icon(for:))

        let recurring = Recurring(
            type: type,
            amount: amount,
            categoryId: state.fields.categoryId,
            walletId: wallet,
            frequency: schedule.frequency,
            month: schedule.month,
            day: schedule.day,
            holidayShift: schedule.holidayShift,
            startDate: schedule.startDate,
            endDate: scheduledEndDate,
            createdAt: .distantPast,
            updatedAt: .distantPast
        )

        let next = recurring.nextDate(onOrAfter: input.today)

        return RecurringListModel.Row(
            id: recurring.id,
            title: title,
            schedule: detail,
            place: rowPlace,
            amount: rowAmount,
            type: type,
            icon: icon,
            next: next,
            closing: closing
        )
    }

    func icon(for category: EntryCategory) -> Icon? {
        input.options?.icon(for: category)
    }

    func icon(for wallet: Wallet) -> Icon? {
        input.options?.icon(for: wallet)
    }
}

extension RecurringEditModel.Output {
    var isEditing: Bool {
        input.editingId != nil
    }

    var problemMessage: String? {
        draft.problems.first.map(message)
    }

    var suggestedHolidayShift: HolidayShift {
        guard state.fields.type != .transfer else {
            return .next
        }

        let glyph = selectedCategory.flatMap { icon(for: $0) }?.glyph

        switch glyph {
        case .salary, .bonus: return .previous
        case .home, .utility, .phone: return .next
        default: return .none
        }
    }
}

private extension RecurringEditModel.Output {
    func message(for problem: RecurringDraft.Problem) -> String {
        switch problem {
        case .amountNotPositive: "金額を入れてください"
        case .missingCategory: "カテゴリを選んでください"
        case .missingWallet: "\(walletTitle)を選んでください"
        case .missingDestination: "\(RecurringEditModel.destinationTitle)を選んでください"
        case .sameWallet: "振替元と振替先を別にしてください"
        case .endBeforeStart: "終わりを始まりより後にしてください"
        case .categoryOnTransfer, .dayOutOfRange, .closingDayOutOfRange,
             .monthOutOfRange, .remindOutOfRange, .feeNegative:
            SettingsEditMessage.saveFailed
        }
    }
}
