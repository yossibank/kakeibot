package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator

internal data class EntrySnapshot(
    val form: EntryForm,
    val calculator: AmountCalculator,
    val feeCalculator: AmountCalculator,
)
