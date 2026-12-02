package com.yossibank.kakeibot.featuremodels.screens.tabs.review.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.icon.Icon
import com.yossibank.kakeibot.core.concepts.review.ReviewKind
import com.yossibank.kakeibot.core.concepts.review.ReviewPeriod
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ObservationRound
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenPerforming
import com.yossibank.kakeibot.featuremodels.shared.model.TabScreenModel
import com.yossibank.kakeibot.store.database.AppDatabase
import com.yossibank.kakeibot.store.queries.methods.setting
import com.yossibank.kakeibot.store.queries.methods.settingUpdates
import com.yossibank.kakeibot.store.queries.types.EntryList
import com.yossibank.kakeibot.store.records.settingkeys.SettingKey
import com.yossibank.kakeibot.store.records.settingkeys.monthStartDay
import com.yossibank.kakeibot.store.records.settingkeys.reviewKind
import com.yossibank.kakeibot.store.records.settingkeys.reviewScale
import com.yossibank.kakeibot.store.records.settingkeys.weekStart
import com.yossibank.kakeibot.store.writes.methods.setSetting
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch

class ReviewModel(
    parts: ScreenParts,
    today: LocalDate,
    round: ObservationRound,
) : ScreenPerforming,
    TabScreenModel {
    val state = ReviewModelState(parts.wait)
    val input = ReviewModelInput(today)
    val output = ReviewModelOutput(input, state)

    private val dependencies = Dependencies(parts.database, parts.entryList, round)

    data class Row(
        val key: String,
        val icon: Icon?,
        val name: String,
        val color: String?,
        val amount: Long,
        val ratio: Double,
        val percent: String?,
    )

    data class BalanceBar(
        val title: String,
        val type: Entry.Kind,
        val amount: Long,
        val ratio: Double,
    )

    data class PeriodCursor(
        val offset: Int = 0,
    ) {
        val canMoveForward: Boolean
            get() = offset < 0

        fun moved(count: Int): PeriodCursor {
            val next = offset + count
            return if (next > 0) this else copy(offset = next)
        }

        fun restarted(): PeriodCursor = copy(offset = 0)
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

    suspend fun loadSelection() {
        val database = dependencies.database

        state.task.attempt(failure = loadFailedMessage) {
            input.scale = database.setting(SettingKey.reviewScale)
            input.kind = database.setting(SettingKey.reviewKind)
        }
    }

    fun setScale(scale: ReviewPeriod.Scale) {
        state.restart()
        input.scale = scale
    }

    fun setKind(kind: ReviewKind) {
        input.kind = kind
    }

    suspend fun saveSelection() {
        val database = dependencies.database

        state.task.attempt(failure = ModelTask.saveFailed) {
            database.setSetting(
                key = SettingKey.reviewScale,
                to = input.scale,
            )

            database.setSetting(
                key = SettingKey.reviewKind,
                to = input.kind,
            )
        }
    }

    private suspend fun observeAll() {
        loadSelection()

        val database = dependencies.database

        coroutineScope {
            launch {
                observe(database.settingUpdates(SettingKey.monthStartDay)) {
                    input.monthStartDay = it
                }
            }

            launch {
                observe(database.settingUpdates(SettingKey.weekStart)) { input.weekStart = it }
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
