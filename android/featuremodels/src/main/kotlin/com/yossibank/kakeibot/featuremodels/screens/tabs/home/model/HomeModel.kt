package com.yossibank.kakeibot.featuremodels.screens.tabs.home.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ObservationRound
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.model.TabScreenModel
import com.yossibank.kakeibot.store.database.AppDatabase
import com.yossibank.kakeibot.store.queries.methods.monthOverviewUpdates
import com.yossibank.kakeibot.store.queries.types.EntryList
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flatMapLatest

class HomeModel(
    parts: ScreenParts,
    today: LocalDate,
    round: ObservationRound,
) : TabScreenModel {
    val state = HomeModelState(parts.wait)
    val input = HomeModelInput(today)
    val output = HomeModelOutput(input)

    private val dependencies = Dependencies(parts.database, parts.entryList, round)

    private class Dependencies(
        val database: AppDatabase,
        val entryList: Flow<EntryList>,
        val round: ObservationRound,
    )

    override val errorNotice: ErrorNotice
        get() = state.notices.error

    override val isLoadFailed: Boolean
        get() = false

    override fun setToday(today: LocalDate) {
        input.today = today
    }

    override suspend fun observe() {
        dependencies.round.each { observeOverview() }
    }

    override fun retry() {
        dependencies.round.restart()
    }

    @OptIn(ExperimentalCoroutinesApi::class)
    private suspend fun observeOverview() {
        val overviews = snapshotFlow { input.today }.flatMapLatest { day ->
            dependencies.database.monthOverviewUpdates(
                on = day,
                list = dependencies.entryList,
            )
        }

        state.task.observe(
            values = overviews,
            failure = loadFailedMessage,
            into = input::overview,
        )
    }

    companion object {
        const val loadFailedMessage = "記録を読めませんでした"
    }
}
