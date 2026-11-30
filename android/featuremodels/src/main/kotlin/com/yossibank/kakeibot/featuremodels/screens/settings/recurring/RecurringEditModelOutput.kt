package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.icon.Icon
import com.yossibank.kakeibot.core.shared.Identifier

class RecurringEditModelOutput(
    internal val input: RecurringEditModelInput,
    internal val state: RecurringEditModelState,
) {
    val amount: Int
        get() = state.submodels.calculator.amount

    val fee: Int
        get() = state.submodels.feeCalculator.amount

    fun icon(of: Identifier<Icon>): Icon? = input.options?.icons?.get(of)

    internal val isEditing: Boolean
        get() = input.editingId != null
}
