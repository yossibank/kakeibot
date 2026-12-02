package com.yossibank.kakeibot.featuremodels.screens.entry.sheet

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.featuremodels.screens.entry.model.RemovedItem
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenEditable
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait
import com.yossibank.kakeibot.featuremodels.shared.model.UndoNotice

class EntryItemModelState(
    wait: ScreenWait,
) {
    val notices = Notices(wait)
    val presented = Presented()

    var fields: Fields by mutableStateOf(Fields())
        private set

    data class Fields(
        val draft: EntryItemModel.Draft = EntryItemModel.Draft(),
    ) : ScreenEditable

    class Presented : ScreenEditable {
        var isSlipOpen: Boolean by mutableStateOf(false)
            private set

        internal fun openSlip() {
            isSlipOpen = true
        }

        internal fun closeSlip() {
            isSlipOpen = false
        }
    }

    class Notices(
        wait: ScreenWait,
    ) {
        val removed = UndoNotice<RemovedItem>(wait)
    }

    fun setName(name: String) {
        change { copy(name = name) }
    }

    fun select(taxRate: AmountCalculator.TaxRate?) {
        change { copy(taxRate = taxRate) }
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

    fun halveUnit() {
        change { halved() }
    }

    fun close() {
        presented.closeSlip()
        change { copy(editing = null) }
    }

    internal fun change(change: EntryItemModel.Draft.() -> EntryItemModel.Draft) {
        fields = fields.copy(draft = fields.draft.change())
    }
}
