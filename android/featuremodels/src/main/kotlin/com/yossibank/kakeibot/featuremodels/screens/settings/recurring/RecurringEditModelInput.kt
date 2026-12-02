package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.notification.NotificationAuthorization
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.concepts.recurring.RecurringDraft
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.store.queries.types.EntryOptions

class RecurringEditModelInput(
    val editingId: Identifier<Recurring>?,
    today: LocalDate,
) {
    var today: LocalDate by mutableStateOf(today)
        internal set

    var isHidden: Boolean by mutableStateOf(false)
        internal set

    var loanBalances: Map<Identifier<Wallet>, Long> by mutableStateOf(emptyMap())
        internal set

    var generatedUntil: LocalDate? by mutableStateOf(null)
        internal set

    var options: EntryOptions? by mutableStateOf(null)
        internal set

    var cardBills: List<Recurring> by mutableStateOf(emptyList())
        internal set

    var baseline: RecurringDraft? by mutableStateOf(null)
        internal set

    var authorization by mutableStateOf(NotificationAuthorization.allowed)
        internal set

    internal var restored: RecurringEditModelSaved? = null
}
