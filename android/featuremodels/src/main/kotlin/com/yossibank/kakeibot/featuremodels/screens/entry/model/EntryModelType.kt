package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.entry.Entry

fun EntryModel.Field.field(of: Entry.Kind): EntryModel.Field {
    val isWallet = this == EntryModel.Field.wallet || this == EntryModel.Field.toWallet
    return if (isWallet && of == Entry.Kind.transfer) EntryModel.Field.transfer else this
}

val EntryModelOutput.startField: EntryModel.Field
    get() {
        val isTransfer = state.fields.form.type == Entry.Kind.transfer
        return if (isTransfer) EntryModel.Field.transfer else EntryModel.Field.category
    }

val EntryModelOutput.showsRecent: Boolean
    get() = isBlank && state.focus.field == startField

fun EntryModel.select(type: Entry.Kind) {
    if (state.fields.form.type == type) {
        return
    }

    val isUntouched = !output.isEditing && !output.isChanged

    state.update { withType(type) }

    if (isUntouched && type != Entry.Kind.transfer) {
        setWallet(output.usualWalletId)
    }

    val form = state.fields.form
    val categories = output.categories
    val remembered = form.categoryByType[type]

    val categoryId = when {
        categories.any { it.id == remembered } -> remembered
        categories.any { it.id == form.categoryId } -> form.categoryId
        else -> categories.firstOrNull()?.id
    }

    state.update { withCategory(categoryId) }

    if (type == Entry.Kind.transfer) {
        chooseDestination()
    }

    state.focus(output.startField)

    if (isUntouched) {
        input.baseline = output.snapshot
    }
}

internal fun EntryModel.Field.order(of: Entry.Kind): Int {
    val fields = if (of == Entry.Kind.transfer) transferFields else paymentFields
    return fields.indexOf(field(of)).coerceAtLeast(0)
}

private val transferFields = listOf(
    EntryModel.Field.transfer,
    EntryModel.Field.fee,
    EntryModel.Field.date,
    EntryModel.Field.amount,
)

private val paymentFields = listOf(
    EntryModel.Field.category,
    EntryModel.Field.wallet,
    EntryModel.Field.date,
    EntryModel.Field.amount,
)
