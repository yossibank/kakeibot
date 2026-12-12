package com.yossibank.kakeibot.featuremodels.screens.tabs.home.model

import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.budget.BudgetUsage
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.date.YearMonth
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.featuremodels.shared.entrylist.EntryRowItem
import com.yossibank.kakeibot.featuremodels.shared.period.PeriodText

class HomeModelOutput(
    private val input: HomeModelInput,
) {
    val month: YearMonth?
        get() = input.overview.value?.month

    val periodText: String
        get() {
            val period = input.overview.value?.period ?: return ""
            return PeriodText.range(period)
        }

    val isFailed: Boolean
        get() = input.overview.isFailed

    val todayExpense: Long
        get() = input.overview.value?.todayExpense ?: 0L

    val monthExpense: Long
        get() = input.overview.value?.monthExpense ?: 0L

    val monthIncome: Long
        get() = input.overview.value?.monthIncome ?: 0L

    val usage: BudgetUsage?
        get() = input.overview.value?.budgetUsage

    val middleTitle: String
        get() = if (usage == null) "昨日の支出" else "今月の支出"

    val middleAmount: Long
        get() {
            val overview = input.overview.value ?: return 0L
            return if (usage == null) overview.yesterdayExpense else overview.monthExpense
        }

    val showsNoRecords: Boolean
        get() = input.overview.value?.list != null && recentRows.isEmpty()

    val recentDays: List<HomeRecentDay> by derivedStateOf {
        val list = input.overview.value?.list ?: return@derivedStateOf emptyList()

        list.entries
            .sortedWith(recentOrder)
            .take(recentLimit)
            .groupBy { it.date }
            .map { (date, entries) ->
                HomeRecentDay(
                    date = date,
                    title = dayTitle(date),
                    rows = entries.map { EntryRowItem.of(entry = it, list = list) },
                )
            }
    }

    val recentRows: List<EntryRowItem>
        get() = recentDays.flatMap { it.rows }

    private fun dayTitle(date: LocalDate): String {
        val text = "${date.monthDayText}（${PeriodText.weekday(date)}）"

        return when (date) {
            input.today -> "今日 $text"
            input.today.adding(days = -1) -> "昨日 $text"
            else -> text
        }
    }

    private companion object {
        const val recentLimit = 5

        val recentOrder: Comparator<Entry> =
            compareByDescending<Entry> { it.date }.thenByDescending { it.createdAt }
    }
}
