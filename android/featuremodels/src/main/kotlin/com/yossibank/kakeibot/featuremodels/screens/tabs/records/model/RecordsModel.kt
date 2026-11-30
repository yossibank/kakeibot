package com.yossibank.kakeibot.featuremodels.screens.tabs.records.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.date.YearMonth
import com.yossibank.kakeibot.core.concepts.setting.RecordsLayout
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ObservationRound
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenPerforming
import com.yossibank.kakeibot.featuremodels.shared.model.TabScreenModel
import com.yossibank.kakeibot.store.database.AppDatabase
import com.yossibank.kakeibot.store.queries.methods.settingUpdates
import com.yossibank.kakeibot.store.queries.types.EntryList
import com.yossibank.kakeibot.store.records.settingkeys.SettingKey
import com.yossibank.kakeibot.store.records.settingkeys.monthStartDay
import com.yossibank.kakeibot.store.records.settingkeys.recordsLayout
import com.yossibank.kakeibot.store.records.settingkeys.weekStart
import com.yossibank.kakeibot.store.writes.methods.setSetting
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch

class RecordsModel(
    parts: ScreenParts,
    today: LocalDate,
    round: ObservationRound,
) : ScreenPerforming,
    TabScreenModel {
    val state = RecordsModelState(parts.wait)
    val input = RecordsModelInput(today)
    val output = RecordsModelOutput(input, state)

    private val dependencies = Dependencies(parts.database, parts.entryList, round)

    data class MonthCursor(
        val month: YearMonth? = null,
    ) {
        fun moved(to: YearMonth): MonthCursor = copy(month = to)

        fun current(): MonthCursor = copy(month = null)
    }

    private class Dependencies(
        val database: AppDatabase,
        val entryList: Flow<EntryList>,
        val round: ObservationRound,
    )

    override val errorNotice: ErrorNotice
        get() = state.notices.error

    override val isLoadFailed: Boolean
        get() = input.list.isFailed

    override fun setToday(today: LocalDate) {
        input.today = today
    }

    override suspend fun observe() {
        dependencies.round.each { observeAll() }
    }

    override fun retry() {
        dependencies.round.restart()
    }

    fun move(months: Int) {
        state.move(to = output.shownMonth.adding(months = months))
    }

    suspend fun select(layout: RecordsLayout) {
        input.layout = layout

        state.task.attempt(failure = ModelTask.saveFailed) {
            dependencies.database.setSetting(
                key = SettingKey.recordsLayout,
                to = layout,
            )
        }
    }

    private suspend fun observeAll() {
        val database = dependencies.database

        coroutineScope {
            launch {
                observe(database.settingUpdates(SettingKey.monthStartDay)) { startDay ->
                    if (startDay != input.monthStartDay) {
                        input.monthStartDay = startDay
                        state.openCurrentMonth()
                    }
                }
            }

            launch {
                observe(database.settingUpdates(SettingKey.weekStart)) { input.weekStart = it }
            }

            launch {
                observe(database.settingUpdates(SettingKey.recordsLayout)) { input.layout = it }
            }

            launch {
                state.task.observe(
                    values = dependencies.entryList,
                    failure = loadFailedMessage,
                    into = input::list,
                )
            }
        }
    }

    private suspend fun <Value> observe(
        values: Flow<Value>,
        receive: suspend (Value) -> Unit,
    ) {
        state.task.observe(
            values = values,
            failure = loadFailedMessage,
            receive = receive,
        )
    }

    companion object {
        const val loadFailedMessage = "記録を読めませんでした"
    }
}
