package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.concepts.recurring.RepaymentPlan
import com.yossibank.kakeibot.core.concepts.recurring.dates
import com.yossibank.kakeibot.core.concepts.recurring.endDate
import com.yossibank.kakeibot.core.concepts.recurring.maxCount
import com.yossibank.kakeibot.core.concepts.recurring.scheduledAmount
import com.yossibank.kakeibot.featuremodels.shared.amount.clamped

fun RecurringEditModel.open(panel: RecurringPanel) {
    if (panel == RecurringPanel.count) {
        prepareCount()
    }

    state.presented.panel.show(panel)
}

fun RecurringEditModel.prepareCount() {
    state.setCount(AmountCalculator(amount = output.repaymentCount ?: 0))
}

fun RecurringEditModel.pressCount(key: AmountCalculator.Key) {
    val pressed = state.repayment.count.press(key)
    val isOver = pressed.amount > Recurring.maxCount
    val count = if (isOver) AmountCalculator(amount = Recurring.maxCount) else pressed

    state.setCount(count)

    val end = output.recurring(
        endDate = null,
        finalAmount = null,
    ).endDate(
        afterCount = count.amount,
        from = output.repaymentStart,
    )

    setEnd(end)
}

fun RecurringEditModel.setEnd(date: LocalDate?) {
    state.update { copy(endDate = date) }
    val manualFinal = output.manualFinalAmount(through = date)
    state.useManualCount(final = manualFinal)
}

val RecurringEditModelOutput.countCalculator: AmountCalculator
    get() = state.repayment.count

val RecurringEditModelOutput.loanOwed: Int?
    get() {
        if (!isLoanRepayment) {
            return null
        }

        val balance = state.fields.form.toWalletId?.let { input.loanBalances[it] } ?: return null

        return if (balance < 0) (-balance).clamped else null
    }

val RecurringEditModelOutput.autoPlan: RepaymentPlan?
    get() = loanOwed?.let {
        RepaymentPlan.of(
            owed = it,
            amount = amount,
        )
    }

val RecurringEditModelOutput.usesAutoCount: Boolean
    get() = state.repayment.isCountAuto && autoPlan != null

val RecurringEditModelOutput.repaymentStart: LocalDate
    get() {
        val next = input.generatedUntil?.adding(days = 1) ?: state.fields.form.startDate
        return maxOf(state.fields.form.startDate, next)
    }

val RecurringEditModelOutput.scheduledEndDate: LocalDate?
    get() {
        val plan = autoPlan

        if (!usesAutoCount || plan == null) {
            return state.fields.form.endDate
        }

        return autoEndDate(plan)
    }

val RecurringEditModelOutput.finalAmount: Int?
    get() {
        if (!isLoanRepayment) {
            return null
        }

        return if (usesAutoCount) autoPlan?.finalAmount else state.repayment.manualFinal
    }

val RecurringEditModelOutput.repaymentCount: Int?
    get() {
        val end = scheduledEndDate ?: return null

        return recurring(
            endDate = end,
            finalAmount = finalAmount,
        ).dates(
            from = repaymentStart,
            through = end,
        ).size
    }

val RecurringEditModelOutput.plannedTotal: Long?
    get() {
        val end = scheduledEndDate ?: return null

        val planned = recurring(
            endDate = end,
            finalAmount = finalAmount,
        )

        return planned
            .dates(
                from = repaymentStart,
                through = end,
            ).sumOf { planned.scheduledAmount(paidOn = it).toLong() }
    }

val RecurringEditModelOutput.balanceGap: Long?
    get() {
        val owed = loanOwed ?: return null
        val total = plannedTotal ?: return null
        return if (total != owed.toLong()) total - owed else null
    }

internal fun RecurringEditModelOutput.autoEndDate(plan: RepaymentPlan): LocalDate? = recurring(
    endDate = null,
    finalAmount = null,
).endDate(
    afterCount = plan.count,
    from = repaymentStart,
)

internal fun RecurringEditModelOutput.manualFinalAmount(through: LocalDate?): Int? {
    val end = through ?: return null
    val owed = loanOwed ?: return null

    val count = recurring(
        endDate = end,
        finalAmount = null,
    ).dates(
        from = repaymentStart,
        through = end,
    ).size

    return RepaymentPlan
        .of(
            owed = owed,
            amount = amount,
            count = count,
        )?.finalAmount
}
