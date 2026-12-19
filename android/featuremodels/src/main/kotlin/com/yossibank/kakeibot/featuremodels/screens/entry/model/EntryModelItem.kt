package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.EntryItem
import com.yossibank.kakeibot.core.concepts.entry.EntryItemTotal
import com.yossibank.kakeibot.featuremodels.shared.amount.AmountText

const val recentItemNameLimit = 50
const val itemSuggestionLimit = 8
const val itemTaxRateLimit = 200

fun EntryModel.addItem(item: EntryItem.Draft) {
    changeItems {
        state.update { copy(items = items + item) }
    }
}

fun EntryModel.updateItem(
    index: Int,
    item: EntryItem.Draft,
) {
    if (index !in state.fields.form.items.indices) {
        return
    }

    changeItems {
        state.update { copy(items = items.toMutableList().also { it[index] = item }) }
    }
}

fun EntryModel.removeItem(index: Int): RemovedItem? {
    val item = state.fields.form.items.getOrNull(index) ?: return null

    changeItems {
        state.update { copy(items = items.toMutableList().also { it.removeAt(index) }) }
    }

    return RemovedItem(
        index = index,
        item = item,
    )
}

fun EntryModel.restoreItem(removed: RemovedItem) {
    changeItems {
        state.update {
            val restored = items.toMutableList()
            restored.add(minOf(removed.index, restored.size), removed.item)

            copy(items = restored)
        }
    }
}

fun EntryModel.setTaxIncluded(isIncluded: Boolean) {
    changeItems {
        state.update { copy(taxIncluded = isIncluded) }
    }
}

fun EntryModel.adjustToItems() {
    if (!output.canAdjustToItems) {
        return
    }

    state.setAmount(output.itemTotal.toInt())
}

fun EntryItem.Draft.quantityText(): String? {
    if (quantity <= 1) {
        return null
    }

    val price = unitPrice()

    return if (price.second > 1) {
        "${price.second} × ${AmountText.text(price.first)}"
    } else {
        "×$quantity"
    }
}

fun EntryItem.Draft.unitPrice(): Pair<Int, Int> {
    if (quantity <= 1 || amount % quantity != 0) {
        return amount to 1
    }

    return amount / quantity to quantity
}

val EntryModelOutput.showsItems: Boolean
    get() = state.fields.form.type != Entry.Kind.transfer

val EntryModelOutput.itemTotals: EntryItemTotal
    get() = state.itemTotals

val EntryModelOutput.itemTotal: Long
    get() = itemTotals.total

val EntryModelOutput.itemAdjustment: Long
    get() = amount - itemTotal

val EntryModelOutput.itemCount: Int
    get() = state.fields.form.items.sumOf { it.quantity }

val EntryModelOutput.hasItemAdjustment: Boolean
    get() = state.hasItemAdjustment

val EntryModelOutput.canAdjustToItems: Boolean
    get() = itemTotal in 0..AmountCalculator.maxValue.toLong()

val EntryModelState.itemTotals: EntryItemTotal
    get() = EntryItemTotal(
        items = fields.form.items,
        taxIncluded = fields.form.taxIncluded,
    )

val EntryModelState.hasItemAdjustment: Boolean
    get() {
        val amount = submodels.calculator.amount.toLong()
        return fields.form.items.isNotEmpty() && amount != itemTotals.total
    }

val EntryModelOutput.showsSwipeHint: Boolean
    get() = !input.itemHistory.isSwipeShown && state.fields.form.items.isNotEmpty()

fun EntryModelOutput.itemTaxRate(
    name: String,
    otherwise: AmountCalculator.TaxRate?,
): AmountCalculator.TaxRate? {
    val listed = state.fields.form.items.lastOrNull { it.name == name && it.amount > 0 }

    if (listed != null) {
        return listed.taxRate
    }

    if (name !in input.itemHistory.taxRates) {
        return otherwise
    }

    return input.itemHistory.taxRates[name]
}

fun EntryModelOutput.itemNameSuggestions(text: String): List<String> {
    val trimmed = text.trim()

    val names = if (trimmed.isEmpty()) {
        input.itemHistory.names
    } else {
        input.itemHistory.names.filter { it != trimmed && it.contains(trimmed, ignoreCase = true) }
    }

    return names.take(itemSuggestionLimit)
}

private fun EntryModel.changeItems(change: () -> Unit) {
    val follows = output.amount == 0 || output.itemAdjustment == 0L

    change()

    if (follows) {
        adjustToItems()
    }
}
