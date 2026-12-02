package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.HolidayShift
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.concepts.recurring.RecurringDraft
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenEditable
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait
import com.yossibank.kakeibot.featuremodels.shared.model.Shown

class RecurringEditModelState(
    today: LocalDate,
    type: Entry.Kind,
    isScheduleOpen: Boolean,
    wait: ScreenWait,
) {
    val notices = Notices(wait)
    val task = ModelTask(notices.error)
    val presented = Presented(isScheduleOpen)
    val submodels = Submodels()

    var fields: Fields by mutableStateOf(
        Fields(
            form = RecurringEditForm.starting(
                today = today,
                type = type,
            ),
        ),
    )
        private set

    var repayment: RecurringRepayment by mutableStateOf(RecurringRepayment())
        private set

    data class Fields(
        val form: RecurringEditForm,
        val isHolidayShiftChosen: Boolean = false,
    ) : ScreenEditable

    class Presented(
        isScheduleOpen: Boolean,
    ) : ScreenEditable {
        val panel = Shown<RecurringPanel>()

        var isScheduleOpen: Boolean by mutableStateOf(isScheduleOpen)
            private set

        fun toggleSchedule() {
            isScheduleOpen = !isScheduleOpen
        }
    }

    class Notices(
        wait: ScreenWait,
    ) {
        val error = ErrorNotice(wait)
    }

    class Submodels {
        var calculator by mutableStateOf(AmountCalculator())
            internal set

        var feeCalculator by mutableStateOf(AmountCalculator())
            internal set
    }

    fun toggleSchedule() {
        presented.toggleSchedule()
    }

    fun update(change: RecurringEditForm.() -> RecurringEditForm) {
        fields = fields.copy(form = fields.form.change())
    }

    fun select(wallet: Identifier<Wallet>) {
        update { withWallet(wallet) }
    }

    fun choose(shift: HolidayShift) {
        fields = fields.copy(
            form = fields.form.copy(holidayShift = shift),
            isHolidayShiftChosen = true,
        )
    }

    fun press(key: AmountCalculator.Key) {
        submodels.calculator = submodels.calculator.press(key)
    }

    fun pressFee(key: AmountCalculator.Key) {
        submodels.feeCalculator = submodels.feeCalculator.press(key)
    }

    fun setFee(amount: Int) {
        submodels.feeCalculator = AmountCalculator(amount = amount)
    }

    fun useAutoCount() {
        repayment = repayment.usingAutoCount()
    }

    fun load(recurring: Recurring) {
        val draft = RecurringDraft(recurring = recurring)

        update { RecurringEditForm.of(draft) }
        submodels.calculator = AmountCalculator(amount = draft.amount)
        submodels.feeCalculator = AmountCalculator(amount = draft.fee)
        repayment = repayment.loaded(final = recurring.finalAmount)
    }

    internal fun restore(saved: RecurringEditModelSaved) {
        fields = saved.fields
        submodels.calculator = AmountCalculator(amount = saved.amount)
        submodels.feeCalculator = AmountCalculator(amount = saved.fee)
        repayment = saved.repayment
    }

    internal fun setCount(count: AmountCalculator) {
        repayment = repayment.counted(count)
    }

    internal fun useManualCount(final: Int?) {
        repayment = repayment.usingManualCount(final)
    }

    internal fun setCountAuto(isAuto: Boolean) {
        repayment = repayment.countAuto(isAuto)
    }
}
