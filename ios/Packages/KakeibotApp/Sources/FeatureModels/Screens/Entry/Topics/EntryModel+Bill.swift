import Core
import Foundation
import Store

public extension EntryModel {
    struct BillChoice: Hashable {
        public let date: LocalDate
        public let title: String
        public let period: ClosedRange<LocalDate>?
    }
}

public extension EntryModel {
    func selectBill(_ date: LocalDate) {
        let isUsual = date == output.billChoices.first?.date
        let billMonth = isUsual ? nil : output.billRecurring?.occurrenceMonth(of: date)
        state.submodels.payment.setBillMonth(billMonth)
    }
}

public extension EntryModel.Output {
    var billText: String? {
        guard
            state.payment.billMonth != nil,
            let date = selectedBillDate
        else {
            return nil
        }

        return Recurring.billText(paidOn: date)
    }

    var billRecurring: Recurring? {
        guard
            state.fields.type != .transfer,
            let walletId = state.payment.walletId
        else {
            return nil
        }

        return input.cardBills.cardBill(paidBy: walletId)
    }

    var billChoices: [EntryModel.BillChoice] {
        guard let bill = billRecurring else {
            return []
        }

        let dates = bill.billDates(for: state.payment.date, count: Recurring.billChoiceCount)

        return zip(dates, Recurring.billShiftTitles).map { date, title in
            EntryModel.BillChoice(
                date: date,
                title: title,
                period: bill.billingPeriod(paidOn: date)
            )
        }
    }

    var selectedBillDate: LocalDate? {
        let choices = billChoices
        let recurring = billRecurring
        let billMonth = state.payment.billMonth

        let chosen = choices.first {
            recurring?.occurrenceMonth(of: $0.date) == billMonth
        }

        return chosen?.date ?? choices.first?.date
    }
}
