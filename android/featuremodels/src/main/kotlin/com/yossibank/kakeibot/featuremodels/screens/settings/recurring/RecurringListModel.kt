package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenClock
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.notice.Deletion
import com.yossibank.kakeibot.featuremodels.shared.settingsparts.hint.SettingsFoldInput
import com.yossibank.kakeibot.featuremodels.shared.settingsparts.hint.SettingsFoldModel
import com.yossibank.kakeibot.store.database.AppDatabase
import com.yossibank.kakeibot.store.queries.methods.recurringUpdates
import com.yossibank.kakeibot.store.queries.methods.settingUpdates
import com.yossibank.kakeibot.store.queries.types.EntryList
import com.yossibank.kakeibot.store.records.settingkeys.SettingKey
import com.yossibank.kakeibot.store.records.settingkeys.monthStartDay
import com.yossibank.kakeibot.store.writes.methods.deleteRecurring
import com.yossibank.kakeibot.store.writes.methods.reorder
import com.yossibank.kakeibot.store.writes.methods.restore
import com.yossibank.kakeibot.store.writes.methods.setRecurringHidden
import com.yossibank.kakeibot.store.writes.types.RecurringTable
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch

class RecurringListModel(
    parts: ScreenParts,
    today: LocalDate,
    opening: Identifier<Recurring>? = null,
) : SettingsFoldModel {
    val state = RecurringListModelState(opening?.let { Editing.Existing(it) }, parts.wait)
    val input = RecurringListModelInput(today)
    val output = RecurringListModelOutput(input, state)

    private val dependencies = Dependencies(parts.database, parts.clock, parts.entryList)

    sealed interface Editing {
        data object New : Editing

        data class Existing(
            val id: Identifier<Recurring>,
        ) : Editing
    }

    sealed interface DeleteTarget {
        data object AllHidden : DeleteTarget

        data class One(
            val id: Identifier<Recurring>,
        ) : DeleteTarget
    }

    private class Dependencies(
        val database: AppDatabase,
        val clock: ScreenClock,
        val entryList: Flow<EntryList>,
    )

    override suspend fun loadFold(fold: SettingsFoldInput) {
        fold.load(from = dependencies.database)
    }

    override suspend fun setFold(
        fold: SettingsFoldInput,
        isClosed: Boolean,
    ) {
        fold.save(
            isClosed = isClosed,
            to = dependencies.database,
        )
    }

    fun setToday(today: LocalDate) {
        input.today = today
    }

    suspend fun observe() {
        val database = dependencies.database

        coroutineScope {
            launch {
                observe(database.recurringUpdates(includingHidden = true)) { input.recurrings = it }
            }

            launch {
                observe(dependencies.entryList) { input.list = it }
            }

            observe(database.settingUpdates(SettingKey.monthStartDay)) { input.monthStartDay = it }
        }
    }

    fun move(
        id: Identifier<Recurring>,
        to: Int,
    ) {
        state.move(
            id = id,
            to = to,
            among = output.visible.map { it.id },
        )
    }

    suspend fun toggleHiddenList() {
        setFold(
            fold = input.hiddenList,
            isClosed = input.hiddenList.isClosed != true,
        )
    }

    suspend fun finishMoving() {
        val order = state.fields.movingOrder ?: return
        val others = input.recurrings.map { it.id }.filter { it !in order }

        state.task.attempt(failure = ORDER_FAILED) {
            dependencies.database.reorder(
                RecurringTable,
                ids = order + others,
                at = dependencies.clock.now,
            )
        }

        state.cancelMoving()
    }

    suspend fun hide(id: Identifier<Recurring>): Boolean {
        state.cancelMoving()

        val isHidden = setHidden(
            id = id,
            isHidden = true,
            failure = HIDE_FAILED,
        )

        if (isHidden) {
            state.notices.hidden.show(id)
        }

        return isHidden
    }

    suspend fun show(id: Identifier<Recurring>): Boolean = setHidden(
        id = id,
        isHidden = false,
        failure = SHOW_FAILED,
    )

    suspend fun delete(id: Identifier<Recurring>): Deletion? {
        state.cancelMoving()

        val deletion = state.task.attempt(failure = DELETE_FAILED) { remove(id) }

        deletion?.let(state.notices.deleted::show) ?: state.notices.deleted.dismiss()

        return deletion
    }

    suspend fun deleteHidden(): Deletion? {
        state.cancelMoving()

        val deletions = output.hidden.map { recurring ->
            ModelTask.quiet { remove(recurring.id) }
        }

        if (deletions.any { it == null }) {
            state.notices.error.show(BULK_DELETE_FAILED)
        }

        val deletion = deletions.filterNotNull().takeIf { it.isNotEmpty() }?.let(Deletion::merging)

        deletion?.let(state.notices.deleted::show)

        return deletion
    }

    fun receive(deletion: Deletion) {
        state.notices.deleted.show(deletion)
    }

    fun receiveHidden(id: Identifier<Recurring>) {
        state.notices.hidden.show(id)
    }

    suspend fun restore(deletion: Deletion) {
        state.task.attempt(failure = ModelTask.restoreFailed) {
            dependencies.database.restore(deletion.store)
        }
    }

    private suspend fun remove(id: Identifier<Recurring>): Deletion = Deletion(
        store = dependencies.database.deleteRecurring(
            id = id,
            at = dependencies.clock.now,
        ),
    )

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

    private suspend fun setHidden(
        id: Identifier<Recurring>,
        isHidden: Boolean,
        failure: String,
    ): Boolean {
        val done = state.task.attempt(failure = failure) {
            dependencies.database.setRecurringHidden(
                id = id,
                isHidden = isHidden,
                today = input.today,
                at = dependencies.clock.now,
            )
        }

        return done != null
    }

    companion object {
        const val loadFailedMessage = "固定費を読めませんでした"

        private const val HIDE_FAILED = "非表示にできませんでした"
        private const val SHOW_FAILED = "表示に戻せませんでした"
        private const val DELETE_FAILED = "削除できませんでした"
        private const val ORDER_FAILED = "並びを保存できませんでした"
        private const val BULK_DELETE_FAILED = "削除できないものがありました"

        fun title(type: Entry.Kind): String = if (type == Entry.Kind.transfer) "振替" else "固定費"
    }
}
