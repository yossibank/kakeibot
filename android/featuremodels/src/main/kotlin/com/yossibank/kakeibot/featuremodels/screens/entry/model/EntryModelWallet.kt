package com.yossibank.kakeibot.featuremodels.screens.entry.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.store.queries.methods.entry

val EntryModelOutput.wallets: List<Wallet>
    get() {
        val wallets = input.options?.wallets ?: emptyList()

        if (!isEditing) {
            return wallets
        }

        val kept = listOfNotNull(state.fields.form.walletId, state.fields.form.toWalletId)
            .filter { id -> wallets.none { it.id == id } }
            .mapNotNull { input.history?.wallets?.get(it) }

        return (wallets + kept).sortedBy { it.sortOrder }
    }

val EntryModelOutput.wallet: Wallet?
    get() = wallets.firstOrNull { it.id == state.fields.form.walletId }

val EntryModelOutput.toWallet: Wallet?
    get() = wallets.firstOrNull { it.id == state.fields.form.toWalletId }

fun EntryModelOutput.wallet(of: Identifier<Wallet>?): Wallet? = wallets.firstOrNull { it.id == of }

fun EntryModel.select(wallet: Wallet) {
    setWallet(wallet.id)
    val isTransfer = state.fields.form.type == Entry.Kind.transfer
    state.focus(if (isTransfer) EntryModel.Field.transfer else EntryModel.Field.amount)
}

internal val EntryModelOutput.usualWalletId: Identifier<Wallet>?
    get() {
        val type = state.fields.form.type

        val recent = input.history?.entries.orEmpty()
            .filter { it.type == type && type != Entry.Kind.transfer && it.transferId == null }
            .maxByOrNull { it.createdAt }
            ?.walletId

        return if (wallets.any { it.id == recent }) recent else wallets.firstOrNull()?.id
    }

internal fun EntryModel.setWallet(id: Identifier<Wallet>?) {
    val form = state.fields.form

    val moved = form.withWallet(
        id = id,
        offering = output.categories(of = form.type, walletId = id),
        allCategories = output.allCategories,
        allTags = output.allTags,
    )

    state.update { moved }
}
