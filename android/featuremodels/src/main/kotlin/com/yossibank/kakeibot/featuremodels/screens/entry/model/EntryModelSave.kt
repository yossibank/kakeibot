package com.yossibank.kakeibot.featuremodels.screens.entry.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.store.queries.methods.entry

suspend fun EntryModel.recordAgain() {
    input.editingId = null
    input.original = null
    input.originalFee = null
    state.startAgain(today = input.today)

    if (output.wallets.none { it.id == state.fields.form.walletId }) {
        setWallet(output.wallets.firstOrNull()?.id)
    }

    if (output.wallets.none { it.id == state.fields.form.toWalletId }) {
        state.update { copy(toWalletId = null) }
    }

    if (state.fields.form.type == Entry.Kind.transfer) {
        chooseDestination()
    } else if (output.categories.none { it.id == state.fields.form.categoryId }) {
        state.update { withCategory(output.categories.firstOrNull()?.id) }
    }

    if (output.tags.none { it.id == state.fields.form.tagId && it.archivedAt == null }) {
        state.update { copy(tagId = null) }
    }

    state.task.attempt(describe = ::describe) {
        loadHistory()
    }

    input.baseline = output.snapshot
    state.notices.error.inform(recordAgainMessage)
}

suspend fun EntryModel.startNext() {
    state.clear()
    state.focus(output.startField)

    state.task.attempt(describe = ::describe) {
        loadHistory()
    }

    input.baseline = output.snapshot
}

private const val recordAgainMessage = "同じ内容で新しい記録にしました"
