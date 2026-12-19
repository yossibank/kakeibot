package com.yossibank.kakeibot.featuremodels.screens.entry.sheet

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.featuremodels.screens.entry.model.RemovedItem
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenEditable
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenOutcome
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait
import com.yossibank.kakeibot.featuremodels.shared.model.Shown
import com.yossibank.kakeibot.featuremodels.shared.model.TimedNotice

class EntryItemModelState(
    rowCount: Int,
    wait: ScreenWait,
) {
    val notices = Notices(wait)
    val presented = Presented(rowCount)
    val outcome = ScreenOutcome<EntryItemModel.ScrollTarget>()

    var fields: Fields by mutableStateOf(Fields())
        private set

    data class Fields(
        val draft: EntryItemModel.Draft = EntryItemModel.Draft(),
    ) : ScreenEditable

    class Notices(
        wait: ScreenWait,
    ) {
        val added = TimedNotice<Int>(
            wait = wait,
            duration = EntryItemModel.addedDuration,
        )

        val swipeHint = TimedNotice<Int>(
            wait = wait,
            duration = EntryItemModel.swipeHintDuration,
        )
    }

    data class RowKeys(
        val keys: List<Int>,
        val next: Int,
    ) {
        fun following(count: Int): RowKeys {
            if (keys.size == count) {
                return this
            }

            return RowKeys(
                keys = List(count) { next + it },
                next = next + count,
            )
        }

        fun inserting(index: Int): RowKeys {
            val inserted = keys.toMutableList().also { it.add(index, next) }
            return RowKeys(keys = inserted, next = next + 1)
        }

        fun removing(index: Int): RowKeys {
            val removed = keys.toMutableList().also { it.removeAt(index) }
            return copy(keys = removed)
        }

        companion object {
            fun of(count: Int): RowKeys = RowKeys(keys = List(count) { it }, next = count)
        }
    }

    class Presented(
        rowCount: Int,
    ) : ScreenEditable {
        val overlay = Shown<EntryItemModel.Overlay>()

        var isSlipOpen: Boolean by mutableStateOf(false)
            private set

        var isBreakdownOpen: Boolean by mutableStateOf(false)
            private set

        var step: EntryItemModel.Step by mutableStateOf(EntryItemModel.Step.itemName)
            private set

        var isNameSubmitted: Boolean by mutableStateOf(false)
            private set

        var cancelled: List<RemovedItem> by mutableStateOf(emptyList())
            private set

        var struckRow: Int? by mutableStateOf(null)
            private set

        var rows: RowKeys by mutableStateOf(RowKeys.of(rowCount))
            private set

        fun toggleBreakdown() {
            isBreakdownOpen = !isBreakdownOpen
        }

        internal fun openSlip() {
            isSlipOpen = true
        }

        internal fun closeSlip() {
            isSlipOpen = false
            step = EntryItemModel.Step.itemName
        }

        internal fun markNameSubmitted(isSubmitted: Boolean) {
            isNameSubmitted = isSubmitted
        }

        internal fun moveTo(step: EntryItemModel.Step) {
            this.step = step
        }

        internal fun strike(index: Int?) {
            struckRow = index
        }

        internal fun cancel(removed: RemovedItem) {
            cancelled = cancelled + removed
        }

        internal fun takeLastCancelled(): RemovedItem? {
            val last = cancelled.lastOrNull() ?: return null
            cancelled = cancelled.dropLast(1)
            return last
        }

        internal fun followRows(count: Int) {
            rows = rows.following(count)
        }

        internal fun insertRowKey(index: Int) {
            rows = rows.inserting(index)
        }

        internal fun removeRowKey(index: Int) {
            rows = rows.removing(index)
        }
    }

    fun setName(name: String) {
        change { copy(name = name) }
    }

    fun select(taxRate: AmountCalculator.TaxRate?) {
        change {
            copy(
                taxRate = taxRate,
                hasChosenTaxRate = true,
            )
        }
    }

    fun enter(target: EntryItemModel.Target) {
        change { copy(target = target) }
    }

    fun toggleDiscount() {
        change { copy(isDiscount = !isDiscount) }
    }

    fun press(key: AmountCalculator.Key) {
        change { pressed(key) }
    }

    fun close() {
        presented.closeSlip()
        change { copy(editing = null) }
    }

    internal fun change(change: EntryItemModel.Draft.() -> EntryItemModel.Draft) {
        fields = fields.copy(draft = fields.draft.change())
    }
}
