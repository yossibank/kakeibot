package com.yossibank.kakeibot.featuremodels.screens.entry.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplate
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.store.queries.methods.entry
import com.yossibank.kakeibot.store.queries.types.EntryList
import com.yossibank.kakeibot.store.queries.types.EntryOptions

class EntryModelInput(
    today: LocalDate,
    editingId: Identifier<Entry>?,
) {
    var today: LocalDate by mutableStateOf(today)
        internal set

    var editingId: Identifier<Entry>? by mutableStateOf(editingId)
        internal set

    var original: Entry? by mutableStateOf(null)
        internal set

    var originalFee: Entry? by mutableStateOf(null)
        internal set

    var history: EntryList? by mutableStateOf(null)
        internal set

    var itemHistory: ItemHistory by mutableStateOf(ItemHistory())
        internal set

    var recentMemos: List<String> by mutableStateOf(emptyList())
        internal set

    var cardBills: List<Recurring> by mutableStateOf(emptyList())
        internal set

    var options: EntryOptions? by mutableStateOf(null)
        internal set

    var allTemplates: List<EntryTemplate> by mutableStateOf(emptyList())
        internal set

    internal var baseline: EntrySnapshot? by mutableStateOf(null)
    internal var restored: EntryModelSaved? = null

    data class ItemHistory(
        val names: List<String> = emptyList(),
        val taxRates: Map<String, AmountCalculator.TaxRate?> = emptyMap(),
        val isSwipeShown: Boolean = false,
    )
}
