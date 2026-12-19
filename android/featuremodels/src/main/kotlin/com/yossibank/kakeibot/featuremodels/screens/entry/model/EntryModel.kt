package com.yossibank.kakeibot.featuremodels.screens.entry.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.EntryItem
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplateDraft
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenClock
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenPerforming
import com.yossibank.kakeibot.featuremodels.shared.notice.EntryChange
import com.yossibank.kakeibot.store.database.AppDatabase
import com.yossibank.kakeibot.store.database.insertDefaultsIfEmpty
import com.yossibank.kakeibot.store.queries.methods.entry
import com.yossibank.kakeibot.store.queries.methods.entryList
import com.yossibank.kakeibot.store.queries.methods.entryOptions
import com.yossibank.kakeibot.store.queries.methods.recentMemos
import com.yossibank.kakeibot.store.queries.methods.recurrings
import com.yossibank.kakeibot.store.queries.methods.setting
import com.yossibank.kakeibot.store.queries.methods.templates
import com.yossibank.kakeibot.store.records.settingkeys.SettingKey
import com.yossibank.kakeibot.store.records.settingkeys.itemSwipeShown
import com.yossibank.kakeibot.store.writes.methods.EntryWriteError
import com.yossibank.kakeibot.store.writes.methods.EntryWriteException
import com.yossibank.kakeibot.store.writes.methods.deleteEntry
import com.yossibank.kakeibot.store.writes.methods.entryItems
import com.yossibank.kakeibot.store.writes.methods.fee
import com.yossibank.kakeibot.store.writes.methods.itemTaxRates
import com.yossibank.kakeibot.store.writes.methods.recentItemNames
import com.yossibank.kakeibot.store.writes.methods.saveEntryResult
import com.yossibank.kakeibot.store.writes.methods.setSetting
import com.yossibank.kakeibot.store.writes.types.SavedEntry

class EntryModel(
    parts: ScreenParts,
    today: LocalDate,
    editing: Identifier<Entry>? = null,
    date: LocalDate = today,
    saved: String? = null,
) : ScreenPerforming {
    val state = EntryModelState(date, parts.wait)
    val input = EntryModelInput(today, editing).apply { restored = EntryModelSaved.parse(saved) }
    val output = EntryModelOutput(input, state)

    private val dependencies = Dependencies(parts.database, parts.clock)

    enum class Field {
        category,
        wallet,
        toWallet,
        date,
        amount,
        fee,
        transfer,
    }

    sealed interface Outcome {
        data class Closed(
            val change: EntryChange,
        ) : Outcome

        data class Continued(
            val change: EntryChange,
        ) : Outcome
    }

    sealed interface Overlay {
        data object Discard : Overlay

        data object Items : Overlay

        data class Template(
            val draft: EntryTemplateDraft,
        ) : Overlay
    }

    private class Dependencies(
        val database: AppDatabase,
        val clock: ScreenClock,
    )

    suspend fun load() {
        val database = dependencies.database

        state.task.attempt(describe = ::describe) {
            database.insertDefaultsIfEmpty(at = dependencies.clock.now)
            input.options = database.entryOptions()
            input.allTemplates = database.templates()

            input.cardBills = database.recurrings().filter { recurring ->
                recurring.type == Entry.Kind.transfer && recurring.closingDay != null
            }

            val entry = loadEntry()

            if (entry != null) {
                fill(
                    entry = entry,
                    items = database.entryItems(of = entry.id).map { EntryItem.Draft(it) },
                    fee = input.originalFee?.amount ?: 0,
                )
            }

            loadHistory()

            if (entry == null) {
                startNew()
            }

            state.focus(output.startField)
            input.baseline = output.snapshot
            restore()
        }
    }

    suspend fun save(): Boolean {
        val change = store() ?: return false
        state.outcome.send(Outcome.Closed(change))
        return true
    }

    suspend fun saveAndContinue(): Boolean {
        val change = store() ?: return false

        startNext()
        state.outcome.send(Outcome.Continued(change))

        return true
    }

    suspend fun delete(): Boolean {
        val original = input.original

        if (original == null || state.task.isRunning) {
            return false
        }

        val change = state.task.attempt(describe = ::describe) {
            val database = dependencies.database
            val items = database.entryItems(of = original.id)

            val deleted = database.deleteEntry(
                id = original.id,
                at = dependencies.clock.now,
            )

            EntryChange(
                kind = EntryChange.Kind.Deleted,
                entry = original,
                label = output.label(of = original),
                fee = deleted.firstOrNull { it.transferId == original.id },
                items = items,
            )
        }

        if (change != null) {
            state.outcome.send(Outcome.Closed(change))
        }

        return change != null
    }

    suspend fun reloadTemplates() {
        state.task.attempt(describe = ::describe) {
            input.allTemplates = dependencies.database.templates()
        }
    }

    fun setToday(today: LocalDate) {
        input.today = today
    }

    fun close(): Boolean {
        if (output.isChanged) {
            state.presented.overlay.show(EntryModel.Overlay.Discard)
            return false
        }

        return true
    }

    internal suspend fun markSwipeShown() {
        input.itemHistory = input.itemHistory.copy(isSwipeShown = true)

        try {
            dependencies.database.setSetting(
                key = SettingKey.itemSwipeShown,
                to = true,
            )
        } catch (error: Exception) {
            state.notices.error.show(message = ModelTask.saveFailed)
        }
    }

    internal suspend fun loadHistory() {
        val database = dependencies.database

        input.itemHistory = EntryModelInput.ItemHistory(
            names = database.recentItemNames(limit = recentItemNameLimit),
            taxRates = database.itemTaxRates(limit = itemTaxRateLimit),
            isSwipeShown = database.setting(SettingKey.itemSwipeShown),
        )

        input.recentMemos = database.recentMemos(limit = recentMemoLimit)
        input.history = database.entryList()
    }

    internal fun describe(error: Exception): String {
        val isMissing = (error as? EntryWriteException)?.error == EntryWriteError.entryNotFound
        return if (isMissing) "記録が見つかりませんでした" else ModelTask.saveFailed
    }

    private fun startNew() {
        state.update { withCategory(output.categories.firstOrNull()?.id) }
        setWallet(output.usualWalletId)
    }

    private fun fill(
        entry: Entry,
        items: List<EntryItem.Draft>,
        fee: Int,
    ) {
        val form = EntryForm.of(
            entry = entry,
            items = items,
            offering = output.offeredCategories(of = entry.type, walletId = entry.walletId),
            allCategories = output.allCategories,
            allTags = output.allTags,
        )

        state.load(
            form = form,
            amount = entry.amount,
            fee = fee,
        )
    }

    private fun change(
        saved: SavedEntry,
        fee: Entry?,
    ): EntryChange {
        val original = input.original

        val kind = if (original == null) {
            EntryChange.Kind.Recorded
        } else {
            EntryChange.Kind.Edited(
                previous = original,
                previousFee = input.originalFee,
            )
        }

        return EntryChange(
            kind = kind,
            entry = saved.entry,
            label = output.label(of = saved.entry),
            fee = fee,
            clearedNoSpendDays = saved.clearedNoSpendDays,
        )
    }

    private suspend fun store(): EntryChange? {
        val draft = output.draft

        if (draft == null || state.task.isRunning) {
            return null
        }

        val problem = draft.problems.firstOrNull()

        if (problem != null) {
            state.notices.error.show(output.message(of = problem))
            return null
        }

        return state.task.attempt(describe = ::describe) {
            val database = dependencies.database

            val saved = database.saveEntryResult(
                draft = draft,
                editing = input.editingId,
                at = dependencies.clock.now,
            )

            change(
                saved = saved,
                fee = database.fee(of = saved.entry.id),
            )
        }
    }

    private suspend fun loadEntry(): Entry? {
        val database = dependencies.database
        val editing = input.editingId ?: return null
        val missing = EntryWriteException(EntryWriteError.entryNotFound)
        val found = database.entry(editing) ?: throw missing
        val entry = found.transferId?.let { database.entry(it) } ?: found

        input.editingId = entry.id
        input.original = entry
        input.originalFee = database.fee(of = entry.id)

        return entry
    }
}
