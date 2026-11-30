package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.concepts.recurring.nextDate
import com.yossibank.kakeibot.core.concepts.recurring.total
import com.yossibank.kakeibot.featuremodels.shared.amount.clamped
import com.yossibank.kakeibot.store.queries.types.EntryList
import com.yossibank.kakeibot.store.queries.types.amount
import com.yossibank.kakeibot.store.queries.types.icon
import com.yossibank.kakeibot.store.queries.types.place
import com.yossibank.kakeibot.store.queries.types.title
import com.yossibank.kakeibot.store.records.settingkeys.monthStartDay

class RecurringListModelOutput(
    internal val input: RecurringListModelInput,
    internal val state: RecurringListModelState,
) {
    val visible: List<Recurring>
        get() = recurrings(isHidden = false)

    val hidden: List<Recurring>
        get() = recurrings(isHidden = true)

    val monthTotal: Long
        get() {
            val period = input.today
                .periodMonth(startingOn = input.monthStartDay)
                .period(startingOn = input.monthStartDay)

            val entries = input.list?.entries ?: return visible.total(
                of = state.type,
                range = period,
            )

            return visible.total(
                of = state.type,
                range = period,
                entries = entries,
            )
        }

    val emptyText: String
        get() = when (state.type) {
            Entry.Kind.expense -> "家賃やサブスクなどを足すと、ここに並びます"
            Entry.Kind.income -> "給料や年金などを足すと、ここに並びます"
            Entry.Kind.transfer -> "カードの引き落としや積立などを足すと、ここに並びます"
        }

    val rows: List<RecurringRow>
        get() {
            val list = input.list ?: return emptyList()
            return shown.map { row(of = it, list = list) }
        }

    val hiddenRows: List<RecurringRow>
        get() {
            val list = input.list ?: return emptyList()
            return hidden.map { row(of = it, list = list) }
        }

    private fun recurrings(isHidden: Boolean): List<Recurring> =
        input.recurrings.filter { recurring ->
            recurring.type == state.type && (recurring.archivedAt != null) == isHidden
        }

    private val shown: List<Recurring>
        get() {
            val order = state.fields.movingOrder ?: return visible
            val byId = visible.associateBy { it.id }
            return order.mapNotNull { byId[it] }
        }

    private fun row(
        of: Recurring,
        list: EntryList,
    ): RecurringRow {
        val schedule = RecurringText.schedule(
            frequency = of.frequency,
            month = of.month ?: of.startDate.month,
            day = of.day,
        )

        val next = of.nextDate(onOrAfter = input.today)

        return RecurringRow(
            id = of.id,
            title = list.title(of = of) ?: RecurringListModel.title(of.type),
            schedule = RecurringText.detail(
                schedule = schedule,
                holiday = RecurringText.holidayNote(of.holidayShift),
            ),
            place = list.place(of = of),
            amount = list
                .amount(
                    of = of,
                    on = next ?: input.today,
                ).clamped,
            type = of.type,
            icon = list.icon(of = of),
            next = next,
            closing = of.closingDay?.let(RecurringText::closingNote),
        )
    }
}
