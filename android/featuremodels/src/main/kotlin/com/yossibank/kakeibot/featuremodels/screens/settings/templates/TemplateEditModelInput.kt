package com.yossibank.kakeibot.featuremodels.screens.settings.templates

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplateDraft
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.store.queries.types.EntryOptions

class TemplateEditModelInput {
    var options: EntryOptions? by mutableStateOf(null)
        internal set

    var cardBills: List<Recurring> by mutableStateOf(emptyList())
        internal set

    var baseline: EntryTemplateDraft? by mutableStateOf(null)
        internal set

    internal var restored: TemplateEditModelSaved? = null
}
