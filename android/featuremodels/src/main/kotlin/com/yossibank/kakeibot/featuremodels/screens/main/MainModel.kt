package com.yossibank.kakeibot.featuremodels.screens.main

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.notification.PlannedNotification
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenPerforming
import kotlinx.coroutines.delay
import kotlin.time.Duration
import kotlin.time.Duration.Companion.milliseconds
import com.yossibank.kakeibot.core.concepts.entry.Entry as Record

class MainModel(
    tab: Tab = Tab.home,
    visitedTabs: Set<Tab> = setOf(Tab.home),
    sheet: Sheet? = null,
    closeDelay: Duration = sheetCloseDelay,
) : ScreenPerforming {
    val state = MainModelState(TabSelection(tab, visitedTabs), sheet)

    private val dependencies = Dependencies(closeDelay)

    enum class Tab(
        val title: String,
    ) {
        home("ホーム"),
        records("記録"),
        review("振り返り"),
        assets("資産"),
    }

    sealed interface Sheet {
        data object Budget : Sheet

        data class Entry(
            val editing: Identifier<Record>?,
            val date: LocalDate? = null,
        ) : Sheet

        data class Settings(
            val recurring: Identifier<Recurring>? = null,
            val round: Int = 0,
        ) : Sheet
    }

    data class TabSelection(
        val current: Tab = Tab.home,
        val visited: Set<Tab> = setOf(Tab.home),
    ) {
        fun selected(tab: Tab): TabSelection = TabSelection(
            current = tab,
            visited = visited + tab,
        )
    }

    private class Dependencies(
        val closeDelay: Duration,
    )

    suspend fun open(route: PlannedNotification.Route) {
        if (state.presented.sheet.current != null) {
            closeSheet()
        }

        when (route) {
            is PlannedNotification.Route.Recurring -> {
                state.openSettings(recurring = route.id)
            }

            is PlannedNotification.Route.Entry -> {
                state.select(Tab.home)
                state.presented.sheet.show(Sheet.Entry(editing = null, date = route.date))
            }

            else -> {
                state.select(Tab.home)
            }
        }
    }

    fun openEntry(editing: Identifier<Record>?) {
        state.presented.sheet.show(Sheet.Entry(editing = editing))
    }

    fun saved(): List<String> {
        val tabs = listOf(
            state.tabs.current.name,
            state.tabs.visited.joinToString(tabSeparator) { it.name },
        )

        return tabs + savedSheet(state.presented.sheet.current)
    }

    private suspend fun closeSheet() {
        state.presented.sheet.closeAll()
        delay(dependencies.closeDelay)
    }

    companion object {
        val sheetCloseDelay: Duration = 600.milliseconds

        fun restore(saved: List<String>): MainModel = MainModel(
            tab = Tab.valueOf(saved[0]),
            visitedTabs = saved[1].split(tabSeparator).map(Tab::valueOf).toSet(),
            sheet = sheet(saved.drop(2)),
        )
    }
}

private fun savedSheet(sheet: MainModel.Sheet?): List<String> = when (sheet) {
    is MainModel.Sheet.Entry -> listOf(
        entrySheet,
        sheet.editing?.toString().orEmpty(),
        sheet.date?.toString().orEmpty(),
    )

    MainModel.Sheet.Budget -> listOf(budgetSheet)

    is MainModel.Sheet.Settings -> listOf(settingsSheet)

    null -> emptyList()
}

private fun sheet(names: List<String>): MainModel.Sheet? = when (names.firstOrNull()) {
    entrySheet -> MainModel.Sheet.Entry(
        editing = names.getOrNull(1)?.let { Identifier.parse(it) },
        date = names.getOrNull(2)?.let { LocalDate.parse(it) },
    )

    budgetSheet -> MainModel.Sheet.Budget

    settingsSheet -> MainModel.Sheet.Settings()

    else -> null
}

private const val entrySheet = "entry"
private const val budgetSheet = "budget"
private const val settingsSheet = "settings"
private const val tabSeparator = ","
