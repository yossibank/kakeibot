package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import com.yossibank.kakeibot.core.concepts.date.HolidayShift
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.featuremodels.shared.model.ModelSaved
import com.yossibank.kakeibot.featuremodels.shared.model.identifier
import com.yossibank.kakeibot.featuremodels.shared.model.savedText
import kotlinx.serialization.Serializable

@Serializable
internal data class RecurringEditModelSaved(
    val form: RecurringEditFormSaved,
    val isHolidayShiftChosen: Boolean,
    val amount: Int,
    val fee: Int,
    val count: Int,
    val isCountAuto: Boolean,
    val manualFinal: Int?,
) {
    val fields: RecurringEditModelState.Fields
        get() = RecurringEditModelState.Fields(
            form = form.form,
            isHolidayShiftChosen = isHolidayShiftChosen,
        )

    val repayment: RecurringRepayment
        get() = RecurringRepayment(
            count = AmountCalculator(amount = count),
            isCountAuto = isCountAuto,
            manualFinal = manualFinal,
        )

    companion object {
        fun parse(text: String?): RecurringEditModelSaved? = ModelSaved.decode(serializer(), text)
    }
}

@Serializable
internal data class RecurringEditFormSaved(
    val type: Entry.Kind,
    val month: Int,
    val day: Int,
    val startDate: LocalDate,
    val categoryId: String?,
    val walletId: String?,
    val toWalletId: String?,
    val memo: String,
    val frequency: Recurring.Frequency,
    val holidayShift: HolidayShift,
    val closingDay: Int?,
    val endDate: LocalDate?,
    val remindDaysBefore: Int?,
    val billShift: Int,
) {
    constructor(form: RecurringEditForm) : this(
        type = form.type,
        month = form.month,
        day = form.day,
        startDate = form.startDate,
        categoryId = form.categoryId.savedText,
        walletId = form.walletId.savedText,
        toWalletId = form.toWalletId.savedText,
        memo = form.memo,
        frequency = form.frequency,
        holidayShift = form.holidayShift,
        closingDay = form.closingDay,
        endDate = form.endDate,
        remindDaysBefore = form.remindDaysBefore,
        billShift = form.billShift,
    )

    val form: RecurringEditForm
        get() = RecurringEditForm(
            type = type,
            month = month,
            day = day,
            startDate = startDate,
            categoryId = identifier(categoryId),
            walletId = identifier(walletId),
            toWalletId = identifier(toWalletId),
            memo = memo,
            frequency = frequency,
            holidayShift = holidayShift,
            closingDay = closingDay,
            endDate = endDate,
            remindDaysBefore = remindDaysBefore,
            billShift = billShift,
        )
}

fun RecurringEditModel.saved(): String = ModelSaved.encode(
    RecurringEditModelSaved.serializer(),
    RecurringEditModelSaved(
        form = RecurringEditFormSaved(state.fields.form),
        isHolidayShiftChosen = state.fields.isHolidayShiftChosen,
        amount = state.submodels.calculator.amount,
        fee = state.submodels.feeCalculator.amount,
        count = state.repayment.count.amount,
        isCountAuto = state.repayment.isCountAuto,
        manualFinal = state.repayment.manualFinal,
    ),
)
