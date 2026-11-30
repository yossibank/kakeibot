package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.concepts.recurring.total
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

    private fun recurrings(isHidden: Boolean): List<Recurring> =
        input.recurrings.filter { recurring ->
            recurring.type == state.type && (recurring.archivedAt != null) == isHidden
        }
}
