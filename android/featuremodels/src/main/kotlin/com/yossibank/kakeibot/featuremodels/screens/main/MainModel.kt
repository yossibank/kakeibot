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

    private suspend fun closeSheet() {
        state.presented.sheet.closeAll()
        delay(dependencies.closeDelay)
    }

    companion object {
        val sheetCloseDelay: Duration = 600.milliseconds
    }
}
