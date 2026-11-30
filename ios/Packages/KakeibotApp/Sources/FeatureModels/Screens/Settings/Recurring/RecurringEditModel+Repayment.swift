import Core
import Foundation
import Observation
import Store

public extension RecurringEditModel {
    func prepareCount() {
        state.repayment.countCalculator = AmountCalculator(amount: output.repaymentCount ?? 0)
    }

    func pressCount(_ key: AmountCalculator.Key) {
        state.repayment.countCalculator.press(key)

        if state.repayment.countCalculator.amount > Recurring.maxCount {
            state.repayment.countCalculator = AmountCalculator(amount: Recurring.maxCount)
        }

        let count = state.repayment.countCalculator.amount

        let end = output.recurring(endDate: nil, finalAmount: nil).endDate(
            afterCount: count,
            from: output.repaymentStart
        )

        setEnd(end)
    }

    func setEnd(_ date: LocalDate?) {
        state.fields.schedule.endDate = date
        state.repayment.useManualCount(final: output.manualFinalAmount(through: date))
    }

    func useAutoCount() {
        state.repayment.useAutoCount()
    }
}

extension RecurringEditModel {
    func chooseCountMode() {
        guard output.isEditing else {
            state.repayment.setCountAuto(true)
            return
        }

        guard
            let plan = output.autoPlan,
            let end = state.fields.schedule.endDate
        else {
            state.repayment.setCountAuto(false)
            return
        }

        let endsAsPlanned = output.autoEndDate(of: plan) == end
        let finalsAsPlanned = plan.finalAmount == state.repayment.manualFinal

        state.repayment.setCountAuto(endsAsPlanned && finalsAsPlanned)
    }

    func loadLoanBalances() async throws {
        let list = try await dependencies.database.latestEntryList()

        let pairs = output.wallets
            .filter { $0.kind == .loan }
            .map { wallet in
                (wallet.id, list.balance(of: wallet, through: input.today))
            }

        input.loanBalances = Dictionary(uniqueKeysWithValues: pairs)
    }
}

public extension RecurringEditModel.Output {
    var loanOwed: Int? {
        guard
            isLoanRepayment,
            let id = state.fields.toWalletId,
            let balance = input.loanBalances[id],
            balance < 0
        else {
            return nil
        }

        return -balance
    }

    var autoPlan: RepaymentPlan? {
        loanOwed.flatMap { RepaymentPlan(owed: $0, amount: amount) }
    }

    var usesAutoCount: Bool {
        state.repayment.isCountAuto && autoPlan != nil
    }

    var repaymentStart: LocalDate {
        let startDate = state.fields.schedule.startDate
        let next = input.generatedUntil.map { $0.adding(days: 1) } ?? startDate
        return max(startDate, next)
    }

    var scheduledEndDate: LocalDate? {
        guard
            usesAutoCount,
            let plan = autoPlan
        else {
            return state.fields.schedule.endDate
        }

        return autoEndDate(of: plan)
    }

    var finalAmount: Int? {
        guard isLoanRepayment else {
            return nil
        }

        return usesAutoCount ? autoPlan?.finalAmount : state.repayment.manualFinal
    }

    var plannedRecurring: Recurring {
        recurring(endDate: scheduledEndDate, finalAmount: finalAmount)
    }

    var repaymentCount: Int? {
        scheduledEndDate.map { end in
            plannedRecurring.dates(from: repaymentStart, through: end).count
        }
    }

    var plannedTotal: Int? {
        let planned = plannedRecurring

        return scheduledEndDate.map { end in
            planned.dates(from: repaymentStart, through: end)
                .map(planned.scheduledAmount(paidOn:))
                .reduce(0, +)
        }
    }

    var balanceGap: Int? {
        guard
            let owed = loanOwed,
            let total = plannedTotal,
            total != owed
        else {
            return nil
        }

        return total - owed
    }
}

extension RecurringEditModel.Output {
    func recurring(
        endDate: LocalDate?,
        finalAmount: Int?
    ) -> Recurring {
        let schedule = state.fields.schedule

        return Recurring(
            type: state.fields.type,
            amount: amount,
            categoryId: nil,
            walletId: state.fields.walletId ?? Wallet.ID(),
            toWalletId: state.fields.toWalletId,
            frequency: schedule.frequency,
            month: schedule.frequency == .yearly ? schedule.month : nil,
            day: schedule.day,
            holidayShift: schedule.holidayShift,
            finalAmount: finalAmount,
            startDate: schedule.startDate,
            endDate: endDate,
            createdAt: .distantPast,
            updatedAt: .distantPast
        )
    }

    func autoEndDate(of plan: RepaymentPlan) -> LocalDate? {
        recurring(endDate: nil, finalAmount: nil).endDate(
            afterCount: plan.count,
            from: repaymentStart
        )
    }

    func manualFinalAmount(through end: LocalDate?) -> Int? {
        guard
            let end,
            let owed = loanOwed
        else {
            return nil
        }

        let count = recurring(endDate: end, finalAmount: nil)
            .dates(from: repaymentStart, through: end)
            .count

        return RepaymentPlan(owed: owed, amount: amount, count: count)?.finalAmount
    }
}
