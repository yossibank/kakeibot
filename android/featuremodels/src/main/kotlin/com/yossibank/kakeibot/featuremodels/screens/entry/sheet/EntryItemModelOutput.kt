package com.yossibank.kakeibot.featuremodels.screens.entry.sheet

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.EntryItem
import com.yossibank.kakeibot.core.concepts.entry.EntryItemTotal
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModelState
import com.yossibank.kakeibot.featuremodels.screens.entry.model.hasItemAdjustment
import com.yossibank.kakeibot.featuremodels.screens.entry.model.itemTotals

class EntryItemModelOutput(
    private val state: EntryItemModelState,
    private val entry: EntryModelState,
) {
    val isInputting: Boolean
        get() = state.presented.isSlipOpen

    val isNaming: Boolean
        get() = state.presented.step == EntryItemModel.Step.itemName

    val canShowAmount: Boolean
        get() = state.fields.draft.trimmedName.isNotEmpty()

    val canSubmit: Boolean
        get() = state.fields.draft.canSubmit

    val submitTitle: String
        get() = if (state.fields.draft.editing == null) "追加" else "変更"

    val lines: List<EntryItemModel.Line>
        get() {
            val draft = state.fields.draft

            val lines = items.mapIndexed { index, item ->
                if (isInputting && draft.isEditing(index)) {
                    EntryItemModel.Line.Live
                } else {
                    EntryItemModel.Line.Item(
                        index = index,
                        key = rowKey(index),
                        item = item,
                    )
                }
            }

            if (isInputting && draft.editing == null) {
                return lines + EntryItemModel.Line.Live
            }

            return lines
        }

    val liveTotal: Long
        get() {
            val amount = entry.submodels.calculator.amount.toLong()

            if (amount != 0L && amount != entry.itemTotals.total) {
                return amount
            }

            val total = EntryItemTotal(items = liveItems, taxIncluded = taxIncluded).total

            return if (total in 0..AmountCalculator.maxValue.toLong()) total else amount
        }

    val liveCount: Int
        get() {
            val draft = state.fields.draft
            val count = items.sumOf { it.quantity }
            val edited = editedItem

            if (edited != null) {
                return count - edited.quantity + draft.lineQuantity
            }

            return count + if (draft.canSubmit) draft.lineQuantity else 0
        }

    val cancelledCount: Int
        get() = state.presented.cancelled.size

    val canRestore: Boolean
        get() = state.presented.cancelled.isNotEmpty()

    val isStriking: Boolean
        get() = state.presented.struckRow != null

    val marksReduced: Boolean
        get() {
            val rates = items.map { it.taxRate }.toSet()
            return rates.size > 1 && AmountCalculator.TaxRate.reduced in rates
        }

    val hasUnfinishedDraft: Boolean
        get() {
            val draft = state.fields.draft

            if (!isInputting || draft.canSubmit) {
                return false
            }

            return draft.trimmedName.isNotEmpty() || draft.unit.amount > 0
        }

    val showsBreakdown: Boolean
        get() = !isInputting && (state.presented.isBreakdownOpen || entry.hasItemAdjustment)

    fun isReduced(item: EntryItem.Draft): Boolean =
        marksReduced && item.taxRate == AmountCalculator.TaxRate.reduced

    fun isAdded(index: Int): Boolean = state.notices.added.isShowing(index)

    fun isPeeking(index: Int): Boolean = state.notices.swipeHint.isShowing(index)

    fun isStruck(index: Int): Boolean = state.presented.struckRow == index

    fun lineId(target: EntryItemModel.ScrollTarget): String = when (target) {
        is EntryItemModel.ScrollTarget.Row -> EntryItemModel.Line.rowId(rowKey(target.index))
        EntryItemModel.ScrollTarget.Live -> EntryItemModel.Line.liveId
    }

    private val items: List<EntryItem.Draft>
        get() = entry.fields.form.items

    private val taxIncluded: Boolean
        get() = entry.fields.form.taxIncluded

    private val liveItems: List<EntryItem.Draft>
        get() {
            val draft = state.fields.draft

            if (!draft.canSubmit) {
                return items
            }

            val index = draft.editing?.index ?: return items + draft.lineItem

            return items.mapIndexed { at, item -> if (at == index) draft.lineItem else item }
        }

    private val editedItem: EntryItem.Draft?
        get() = state.fields.draft.editing?.index?.let(items::getOrNull)

    private fun rowKey(index: Int): Int {
        val keys = state.presented.rows.keys

        if (keys.size != items.size || index !in keys.indices) {
            return -index - 1
        }

        return keys[index]
    }
}
