package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry

class EntryModelOutput(
    internal val input: EntryModelInput,
    internal val state: EntryModelState,
) {
    val isEditing: Boolean
        get() = input.editingId != null

    val isBlank: Boolean
        get() = !isEditing && amount <= 0

    val amount: Int
        get() = state.submodels.calculator.amount

    val fee: Int
        get() = if (state.fields.form.type ==
            Entry.Kind.transfer
        ) {
            state.submodels.feeCalculator.amount
        } else {
            0
        }

    val activeCalculator: AmountCalculator
        get() = if (state.focus.field ==
            EntryModel.Field.fee
        ) {
            state.submodels.feeCalculator
        } else {
            state.submodels.calculator
        }
}
