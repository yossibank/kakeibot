package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.category.EntryCategory
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.EditFlow
import com.yossibank.kakeibot.featuremodels.shared.model.EditFlowSource
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenClock
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenPerforming
import com.yossibank.kakeibot.featuremodels.shared.notice.Deletion
import com.yossibank.kakeibot.featuremodels.shared.notification.NotificationPermission
import com.yossibank.kakeibot.store.database.AppDatabase
import com.yossibank.kakeibot.store.queries.methods.entryOptions
import com.yossibank.kakeibot.store.queries.methods.latestEntryList
import com.yossibank.kakeibot.store.queries.methods.recurrings
import com.yossibank.kakeibot.store.writes.methods.deleteRecurring
import com.yossibank.kakeibot.store.writes.methods.saveRecurring
import com.yossibank.kakeibot.store.writes.methods.setRecurringHidden

class RecurringEditModel(
    parts: ScreenParts,
    today: LocalDate,
    type: Entry.Kind = Entry.Kind.expense,
    editingId: Identifier<Recurring>? = null,
    permission: NotificationPermission = NotificationPermission.allowed,
    saved: String? = null,
) : ScreenPerforming {
    val state = RecurringEditModelState(today, type, editingId == null, parts.wait)
    val input = RecurringEditModelInput(editingId, today)
    val output = RecurringEditModelOutput(input, state)
    val flow = EditFlow(task = state.task, source = Source())

    private val dependencies = Dependencies(parts.database, parts.clock, permission)

    init {
        input.restored = RecurringEditModelSaved.parse(saved)
    }

    private class Dependencies(
        val database: AppDatabase,
        val clock: ScreenClock,
        val permission: NotificationPermission,
    )

    private inner class Source : EditFlowSource<Unit> {
        override val isEditing: Boolean
            get() = output.isEditing

        override val isChanged: Boolean
            get() = output.isChanged

        override val problem: String?
            get() = output.problem

        override val isHidden: Boolean
            get() = input.isHidden

        override fun rest(): Boolean {
            val isOpen = state.presented.panel.current != null
            state.presented.panel.closeAll()
            return isOpen
        }

        override suspend fun store(): Unit? = save()

        override suspend fun storeHidden(isHidden: Boolean) {
            hide(isHidden)
        }

        override suspend fun remove(): Deletion? = delete()

        override fun deleteFailedMessage(error: Exception): String = ModelTask.saveFailed
    }

    suspend fun load() {
        state.task.attempt(failure = loadFailed) {
            input.options = dependencies.database.entryOptions()
            input.cardBills = dependencies.database.recurrings()
            loadLoanBalances()
            loadRecurring()

            if (state.fields.form.categoryId == null) {
                state.update { copy(categoryId = output.categories.firstOrNull()?.id) }
            }

            suggestHolidayShift()

            if (state.fields.form.walletId == null) {
                state.update { copy(walletId = output.wallets.firstOrNull()?.id) }
            }

            presetDestination()
            chooseCountMode()
            input.baseline = output.draft
            restore()
        }
    }

    fun setToday(today: LocalDate) {
        input.today = today
    }

    fun refreshAuthorization() {
        input.authorization = dependencies.permission.authorization()
    }

    fun select(type: Entry.Kind) {
        if (type == state.fields.form.type) {
            return
        }

        state.update { copy(type = type) }
        state.update { copy(categoryId = output.categories.firstOrNull()?.id) }
        presetDestination()
        suggestHolidayShift()
    }

    fun select(category: Identifier<EntryCategory>) {
        state.update { copy(categoryId = category) }
        suggestHolidayShift()
    }

    internal fun chooseCountMode() {
        if (!output.isEditing) {
            state.setCountAuto(true)
            return
        }

        val plan = output.autoPlan
        val end = state.fields.form.endDate

        if (plan == null || end == null) {
            state.setCountAuto(false)
            return
        }

        val isAuto =
            output.autoEndDate(plan) == end && plan.finalAmount == state.repayment.manualFinal

        state.setCountAuto(isAuto)
    }

    internal fun presetDestination() {
        val form = state.fields.form

        if (form.type != Entry.Kind.transfer || form.toWalletId != null) {
            return
        }

        state.update {
            copy(toWalletId = output.wallets.firstOrNull { it.id != form.walletId }?.id)
        }
    }

    internal fun suggestHolidayShift() {
        if (output.isEditing || state.fields.isHolidayShiftChosen) {
            return
        }

        state.update { copy(holidayShift = output.suggestedHolidayShift) }
    }

    private suspend fun save(): Unit? {
        val saved = state.task.attempt(failure = ModelTask.saveFailed) {
            dependencies.database.saveRecurring(
                draft = output.draft,
                editing = input.editingId,
                today = input.today,
                at = dependencies.clock.now,
            )
        }

        if (saved == null) {
            return null
        }

        if (state.fields.form.remindDaysBefore != null) {
            dependencies.permission.requestIfUndecided()
        }

        return Unit
    }

    private suspend fun delete(): Deletion? {
        val id = input.editingId ?: return null

        return Deletion(
            store = dependencies.database.deleteRecurring(
                id = id,
                at = dependencies.clock.now,
            ),
        )
    }

    private suspend fun hide(isHidden: Boolean) {
        val id = input.editingId ?: return

        dependencies.database.setRecurringHidden(
            id = id,
            isHidden = isHidden,
            today = input.today,
            at = dependencies.clock.now,
        )

        input.isHidden = isHidden
    }

    private fun restore() {
        val restored = input.restored ?: return
        input.restored = null
        state.restore(restored)
    }

    private suspend fun loadLoanBalances() {
        val list = dependencies.database.latestEntryList()

        input.loanBalances = output.wallets
            .filter { it.kind == Wallet.Kind.loan }
            .associate { wallet ->
                wallet.id to list.balance(
                    of = wallet,
                    through = input.today,
                )
            }
    }

    private suspend fun loadRecurring() {
        val id = input.editingId ?: return

        val recurring =
            dependencies.database.recurrings(includingHidden = true).firstOrNull { it.id == id }
                ?: throw IllegalStateException("recurringNotFound")

        input.isHidden = recurring.archivedAt != null
        state.load(recurring)
        input.generatedUntil = recurring.generatedUntil
    }

    companion object {
        val remindChoices: List<Int?> = listOf(null, 0, 1, 3, 7)

        private const val loadFailed = "固定費を読めませんでした"
    }
}
