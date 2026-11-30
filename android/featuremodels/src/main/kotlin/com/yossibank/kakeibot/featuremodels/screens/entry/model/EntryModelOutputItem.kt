package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.EntryItemTotal

const val ITEM_SUGGESTION_LIMIT = 8

val EntryModelOutput.showsItems: Boolean
    get() = state.fields.form.type != Entry.Kind.transfer

val EntryModelOutput.itemTotals: EntryItemTotal
    get() = EntryItemTotal(
        items = state.fields.form.items,
        taxIncluded = state.fields.form.taxIncluded,
    )

val EntryModelOutput.itemTotal: Long
    get() = itemTotals.total

val EntryModelOutput.itemAdjustment: Long
    get() = amount - itemTotal

val EntryModelOutput.itemCount: Int
    get() = state.fields.form.items.sumOf { it.quantity }

val EntryModelOutput.hasItemAdjustment: Boolean
    get() = state.fields.form.items.isNotEmpty() && itemAdjustment != 0L

val EntryModelOutput.canAdjustToItems: Boolean
    get() = itemTotal in 0..AmountCalculator.maxValue.toLong()

fun EntryModelOutput.itemNameSuggestions(text: String): List<String> {
    val trimmed = text.trim()

    val names = if (trimmed.isEmpty()) {
        input.recentItemNames
    } else {
        input.recentItemNames.filter { it != trimmed && it.contains(trimmed, ignoreCase = true) }
    }

    return names.take(ITEM_SUGGESTION_LIMIT)
}
