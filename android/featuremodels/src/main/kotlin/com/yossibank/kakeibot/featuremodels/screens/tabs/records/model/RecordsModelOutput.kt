package com.yossibank.kakeibot.featuremodels.screens.tabs.records.model

import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.date.Weekday
import com.yossibank.kakeibot.core.concepts.date.YearMonth
import com.yossibank.kakeibot.core.concepts.date.weeks
import com.yossibank.kakeibot.core.concepts.entry.EntryDay
import com.yossibank.kakeibot.core.concepts.entry.expenseTotal
import com.yossibank.kakeibot.core.concepts.entry.incomeTotal
import com.yossibank.kakeibot.core.concepts.entry.within
import com.yossibank.kakeibot.featuremodels.screens.tabs.review.parts.ReviewText
import com.yossibank.kakeibot.featuremodels.shared.entrylist.EntryRowItem
import com.yossibank.kakeibot.featuremodels.shared.period.PeriodText
import com.yossibank.kakeibot.store.records.settingkeys.monthStartDay
import com.yossibank.kakeibot.store.records.settingkeys.weekStart

class RecordsModelOutput(
    private val input: RecordsModelInput,
    private val state: RecordsModelState,
) {
    val isLoaded: Boolean
        get() = input.list.isLoaded

    val weekdays: List<Weekday>
        get() = Weekday.week(startingOn = input.weekStart)

    val weeks: List<List<LocalDate?>>
        get() = period.weeks(startingOn = input.weekStart)

    val selectedDate: LocalDate
        get() {
            val period = period
            val date = state.fields.selected

            return when {
                date != null && date in period -> date
                input.today in period -> input.today
                else -> period.start
            }
        }

    val shownMonth: YearMonth
        get() = state.cursor.month ?: input.today.periodMonth(startingOn = input.monthStartDay)

    val period: ClosedRange<LocalDate>
        get() = shownMonth.period(startingOn = input.monthStartDay)

    val monthTitle: String
        get() = "${shownMonth.year}年 ${shownMonth.month}月"

    val periodText: String
        get() = PeriodText.range(period)

    val days: List<EntryDay> by derivedStateOf {
        input.list.value?.days?.within(period) ?: emptyList()
    }

    val expenseTotal: Long
        get() = days.expenseTotal

    val incomeTotal: Long
        get() = days.incomeTotal

    val balance: Long
        get() = incomeTotal - expenseTotal

    val balanceTitle: String
        get() = ReviewText.balanceTitle(balance)

    fun day(on: LocalDate): EntryDay? = daysByDate[on]

    fun rows(of: EntryDay): List<EntryRowItem> {
        val list = input.list.value ?: return emptyList()

        return of.entries.map { entry ->
            EntryRowItem.of(
                entry = entry,
                list = list,
            )
        }
    }

    private val daysByDate: Map<LocalDate, EntryDay> by derivedStateOf {
        days.associateBy { it.date }
    }
}
