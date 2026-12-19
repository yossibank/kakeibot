package com.yossibank.kakeibot.featuremodels.screens.entry.sheet

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.EntryItem
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModelState
import com.yossibank.kakeibot.featuremodels.screens.entry.model.addItem
import com.yossibank.kakeibot.featuremodels.screens.entry.model.itemTaxRate
import com.yossibank.kakeibot.featuremodels.screens.entry.model.removeItem
import com.yossibank.kakeibot.featuremodels.screens.entry.model.restoreItem
import com.yossibank.kakeibot.featuremodels.screens.entry.model.showsSwipeHint
import com.yossibank.kakeibot.featuremodels.screens.entry.model.unitPrice
import com.yossibank.kakeibot.featuremodels.screens.entry.model.updateItem
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait
import kotlin.math.abs
import kotlin.time.Duration.Companion.milliseconds
import kotlin.time.Duration.Companion.seconds

class EntryItemModel(
    entry: EntryModelState,
    private val wait: ScreenWait,
) {
    val state = EntryItemModelState(rowCount = entry.fields.form.items.size, wait = wait)
    val output = EntryItemModelOutput(state, entry)

    enum class Target {
        unit,
        quantity,
    }

    enum class Step {
        itemName,
        amount,
    }

    enum class Overlay {
        discard,
    }

    sealed interface ScrollTarget {
        data class Row(
            val index: Int,
        ) : ScrollTarget

        data object Live : ScrollTarget
    }

    sealed interface Line {
        val id: String

        data class Item(
            val index: Int,
            val key: Int,
            val item: EntryItem.Draft,
        ) : Line {
            override val id: String
                get() = rowId(key)
        }

        data object Live : Line {
            override val id: String
                get() = liveId
        }

        companion object {
            const val liveId = "live"

            fun rowId(key: Int): String = "item-$key"
        }
    }

    data class Editing(
        val index: Int,
        internal val item: EntryItem.Draft,
    )

    data class Draft(
        val name: String = "",
        val taxRate: AmountCalculator.TaxRate? = null,
        val target: Target = Target.unit,
        val unit: AmountCalculator = AmountCalculator(),
        val quantity: AmountCalculator = AmountCalculator(amount = 1),
        val isDiscount: Boolean = false,
        val editing: Editing? = null,
        val startingTaxRate: AmountCalculator.TaxRate? = null,
        val hasChosenTaxRate: Boolean = false,
    ) {
        val trimmedName: String
            get() = name.trim()

        val quantityValue: Int
            get() = maxOf(1, quantity.amount)

        val activeCalculator: AmountCalculator
            get() = if (target == Target.unit) unit else quantity

        val lineQuantity: Int
            get() = keptItem?.quantity ?: quantityValue

        val lineAmount: Long
            get() = keptItem?.amount?.toLong()
                ?: ((if (isDiscount) -1L else 1L) * unit.amount * quantityValue)

        val lineItem: EntryItem.Draft
            get() = EntryItem.Draft(
                name = trimmedName,
                quantity = lineQuantity,
                amount = lineAmount.toInt(),
                taxRate = taxRate,
            )

        val hasPrice: Boolean
            get() = keptItem != null || unit.amount > 0

        val followsSavedTaxRate: Boolean
            get() = editing == null && !hasChosenTaxRate && !isDiscount

        val canSubmit: Boolean
            get() {
                if (trimmedName.isEmpty()) {
                    return false
                }

                if (keptItem != null) {
                    return true
                }

                return unit.amount > 0 && abs(lineAmount) <= AmountCalculator.maxValue
            }

        fun isEditing(index: Int): Boolean = editing?.index == index

        fun pressed(key: AmountCalculator.Key): Draft = when (target) {
            Target.unit -> copy(unit = unit.press(key))
            Target.quantity -> copy(quantity = quantity.press(key))
        }

        fun withQuantity(value: Int): Draft {
            val quantity = AmountCalculator(amount = maxOf(1, value))
            return copy(quantity = quantity)
        }

        fun afterRemoving(index: Int): Draft {
            val editing = editing ?: return this

            if (editing.index <= index) {
                return this
            }

            return copy(editing = editing.copy(index = editing.index - 1))
        }

        fun afterRestoring(index: Int): Draft {
            val editing = editing ?: return this

            if (index > editing.index) {
                return this
            }

            return copy(editing = editing.copy(index = editing.index + 1))
        }

        private val keptItem: EntryItem.Draft?
            get() {
                val item = editing?.item ?: return null
                val price = item.unitPrice()

                val isSame = unit.amount == abs(price.first) &&
                    quantity.amount == price.second &&
                    isDiscount == (item.amount < 0)

                return if (isSame) item else null
            }

        companion object {
            fun editing(
                index: Int,
                item: EntryItem.Draft,
            ): Draft {
                val price = item.unitPrice()

                return Draft(
                    name = item.name,
                    taxRate = item.taxRate,
                    unit = AmountCalculator(amount = abs(price.first)),
                    quantity = AmountCalculator(amount = price.second),
                    isDiscount = item.amount < 0,
                    editing = Editing(index = index, item = item),
                )
            }
        }
    }

    fun reset(entry: EntryModel) {
        val taxRate = entry.state.fields.form.items.lastOrNull()?.taxRate

        state.change {
            Draft(
                taxRate = taxRate,
                startingTaxRate = taxRate,
            )
        }

        state.presented.moveTo(Step.itemName)
    }

    fun startAdding(entry: EntryModel) {
        reset(entry)
        state.presented.openSlip()
    }

    fun edit(
        index: Int,
        entry: EntryModel,
    ) {
        if (state.presented.struckRow != null) {
            return
        }

        val item = entry.state.fields.form.items.getOrNull(index) ?: return

        state.change { Draft.editing(index = index, item = item) }
        state.presented.moveTo(Step.amount)
        state.presented.openSlip()
    }

    fun submitName(entry: EntryModel) {
        state.presented.markNameSubmitted(true)
        showAmount(entry)
    }

    fun takeNameSubmission(): Boolean {
        val isSubmitted = state.presented.isNameSubmitted
        state.presented.markNameSubmitted(false)
        return isSubmitted
    }

    fun showAmount(entry: EntryModel) {
        val draft = state.fields.draft

        if (draft.trimmedName.isEmpty()) {
            return
        }

        state.presented.markNameSubmitted(false)

        if (draft.followsSavedTaxRate) {
            val rate = entry.output.itemTaxRate(
                name = draft.trimmedName,
                otherwise = draft.startingTaxRate,
            )

            state.change { copy(taxRate = rate) }
        }

        state.presented.moveTo(Step.amount)
    }

    fun showName() {
        state.presented.moveTo(Step.itemName)
    }

    fun choose(
        suggestion: String,
        entry: EntryModel,
    ) {
        state.setName(suggestion)
        showAmount(entry)
    }

    fun changeQuantity(step: Int) {
        state.change { withQuantity(quantityValue + step) }
    }

    fun finish(entry: EntryModel): Boolean {
        if (output.hasUnfinishedDraft) {
            state.presented.overlay.show(Overlay.discard)
            return false
        }

        keepReadyDraft(entry)

        return true
    }

    fun keepReadyDraft(entry: EntryModel) {
        if (state.presented.isSlipOpen && state.fields.draft.canSubmit) {
            submit(entry)
        }
    }

    fun submit(entry: EntryModel) {
        val draft = state.fields.draft

        if (!draft.canSubmit) {
            return
        }

        val editing = draft.editing

        if (editing != null) {
            entry.updateItem(
                index = editing.index,
                item = draft.lineItem,
            )

            return
        }

        state.presented.followRows(entry.state.fields.form.items.size)
        entry.addItem(draft.lineItem)
        state.presented.insertRowKey(entry.state.fields.form.items.size - 1)
        state.notices.added.show(entry.state.fields.form.items.size - 1)
        reset(entry)
        state.outcome.send(ScrollTarget.Live)
    }

    fun strike(
        index: Int,
        entry: EntryModel,
    ) {
        if (state.presented.struckRow != null || index !in entry.state.fields.form.items.indices) {
            return
        }

        state.presented.strike(index)
    }

    fun remove(
        index: Int,
        entry: EntryModel,
    ) {
        state.presented.strike(null)
        state.presented.followRows(entry.state.fields.form.items.size)

        val removed = entry.removeItem(index) ?: return

        state.presented.removeRowKey(index)
        state.notices.added.clear()

        if (state.fields.draft.isEditing(index)) {
            reset(entry)
            state.close()
        } else {
            state.change { afterRemoving(index) }
        }

        state.presented.cancel(removed)
    }

    fun restoreLast(entry: EntryModel) {
        if (state.presented.struckRow != null) {
            return
        }

        val removed = state.presented.takeLastCancelled() ?: return

        state.presented.followRows(entry.state.fields.form.items.size)

        val index = minOf(removed.index, entry.state.fields.form.items.size)

        entry.restoreItem(removed)
        state.presented.insertRowKey(index)
        state.change { afterRestoring(index) }
        state.notices.added.show(index)
        state.outcome.send(ScrollTarget.Row(index))
    }

    suspend fun showSwipeHint(entry: EntryModel) {
        if (!entry.output.showsSwipeHint || state.presented.isSlipOpen) {
            return
        }

        var isShown = false

        wait.after(swipeHintDelay) {
            if (!state.presented.isSlipOpen) {
                state.notices.swipeHint.show(0)
                isShown = true
            }
        }.join()

        if (isShown) {
            entry.markSwipeShown()
        }
    }

    companion object {
        val addedDuration = 3.seconds
        val swipeHintDelay = 600.milliseconds
        val swipeHintDuration = 900.milliseconds
    }
}
