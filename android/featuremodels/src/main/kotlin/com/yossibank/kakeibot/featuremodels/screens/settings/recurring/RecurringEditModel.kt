package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.HolidayShift
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.icon.Icon
import com.yossibank.kakeibot.core.concepts.notification.NotificationAuthorization
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.concepts.recurring.RecurringDraft
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.EditFlow
import com.yossibank.kakeibot.featuremodels.shared.model.EditFlowSource
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenClock
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenEditable
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenPerforming
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait
import com.yossibank.kakeibot.featuremodels.shared.model.Shown
import com.yossibank.kakeibot.featuremodels.shared.notice.Deletion
import com.yossibank.kakeibot.featuremodels.shared.notification.NotificationPermission
import com.yossibank.kakeibot.store.database.AppDatabase
import com.yossibank.kakeibot.store.queries.methods.entryOptions
import com.yossibank.kakeibot.store.queries.methods.latestEntryList
import com.yossibank.kakeibot.store.queries.methods.recurrings
import com.yossibank.kakeibot.store.queries.types.EntryOptions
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
    val state = State(today, type, isScheduleOpen = editingId == null, wait = parts.wait)
    val input = Input(editingId, today).apply { restored = RecurringEditModelSaved.parse(saved) }
    val output = Output(input, state)
    val flow = EditFlow(task = state.task, source = Source())

    private val dependencies = Dependencies(parts.database, parts.clock, permission)

    class Presented(
        isScheduleOpen: Boolean,
    ) : ScreenEditable {
        val panel = Shown<RecurringPanel>()

        var isScheduleOpen: Boolean by mutableStateOf(isScheduleOpen)
            private set

        fun toggleSchedule() {
            isScheduleOpen = !isScheduleOpen
        }
    }

    class Notices(
        wait: ScreenWait,
    ) {
        val error = ErrorNotice(wait)
    }

    class Submodels {
        var calculator by mutableStateOf(AmountCalculator())
            internal set

        var feeCalculator by mutableStateOf(AmountCalculator())
            internal set
    }

    data class Fields(
        val form: RecurringEditForm,
        val isHolidayShiftChosen: Boolean = false,
    ) : ScreenEditable

    class State(
        today: LocalDate,
        type: Entry.Kind,
        isScheduleOpen: Boolean,
        wait: ScreenWait,
    ) {
        val notices = Notices(wait)
        val task = ModelTask(notices.error)
        val presented = Presented(isScheduleOpen)
        val submodels = Submodels()

        var fields: Fields by mutableStateOf(
            Fields(
                form = RecurringEditForm.starting(
                    today = today,
                    type = type,
                ),
            ),
        )
            private set

        var repayment: RecurringRepayment by mutableStateOf(RecurringRepayment())
            private set

        fun toggleSchedule() {
            presented.toggleSchedule()
        }

        fun update(change: RecurringEditForm.() -> RecurringEditForm) {
            fields = fields.copy(form = fields.form.change())
        }

        fun select(wallet: Identifier<Wallet>) {
            update { withWallet(wallet) }
        }

        fun choose(shift: HolidayShift) {
            fields = fields.copy(
                form = fields.form.copy(holidayShift = shift),
                isHolidayShiftChosen = true,
            )
        }

        fun press(key: AmountCalculator.Key) {
            submodels.calculator = submodels.calculator.press(key)
        }

        fun pressFee(key: AmountCalculator.Key) {
            submodels.feeCalculator = submodels.feeCalculator.press(key)
        }

        fun setFee(amount: Int) {
            submodels.feeCalculator = AmountCalculator(amount = amount)
        }

        fun useAutoCount() {
            repayment = repayment.usingAutoCount()
        }

        fun load(recurring: Recurring) {
            val draft = RecurringDraft(recurring = recurring)

            update { RecurringEditForm.of(draft) }
            submodels.calculator = AmountCalculator(amount = draft.amount)
            submodels.feeCalculator = AmountCalculator(amount = draft.fee)
            repayment = repayment.loaded(final = recurring.finalAmount)
        }

        internal fun restore(saved: RecurringEditModelSaved) {
            fields = saved.fields
            submodels.calculator = AmountCalculator(amount = saved.amount)
            submodels.feeCalculator = AmountCalculator(amount = saved.fee)
            repayment = saved.repayment
        }

        internal fun setCount(count: AmountCalculator) {
            repayment = repayment.counted(count)
        }

        internal fun useManualCount(final: Int?) {
            repayment = repayment.usingManualCount(final)
        }

        internal fun setCountAuto(isAuto: Boolean) {
            repayment = repayment.countAuto(isAuto)
        }
    }

    class Input(
        val editingId: Identifier<Recurring>?,
        today: LocalDate,
    ) {
        var today: LocalDate by mutableStateOf(today)
            internal set

        var isHidden: Boolean by mutableStateOf(false)
            internal set

        var loanBalances: Map<Identifier<Wallet>, Long> by mutableStateOf(emptyMap())
            internal set

        var generatedUntil: LocalDate? by mutableStateOf(null)
            internal set

        var options: EntryOptions? by mutableStateOf(null)
            internal set

        var cardBills: List<Recurring> by mutableStateOf(emptyList())
            internal set

        var baseline: RecurringDraft? by mutableStateOf(null)
            internal set

        var authorization by mutableStateOf(NotificationAuthorization.allowed)
            internal set

        internal var restored: RecurringEditModelSaved? = null
    }

    class Output(
        internal val input: Input,
        internal val state: State,
    ) {
        val amount: Int
            get() = state.submodels.calculator.amount

        val fee: Int
            get() = state.submodels.feeCalculator.amount

        fun icon(of: Identifier<Icon>): Icon? = input.options?.icons?.get(of)

        internal val isEditing: Boolean
            get() = input.editingId != null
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
        state.task.attempt(failure = LOAD_FAILED) {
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

        private const val LOAD_FAILED = "固定費を読めませんでした"
    }
}
