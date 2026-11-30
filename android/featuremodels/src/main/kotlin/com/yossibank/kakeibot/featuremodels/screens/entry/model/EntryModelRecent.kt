package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.category.EntryCategory
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.recurring.billMonth
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.amount.FeeChoiceRow

const val recentEntryLimit = 3
const val recentTransferLimit = 3

fun EntryModel.applyRecent(entry: Entry) {
    output.wallet(of = entry.walletId)?.let { wallet ->
        setWallet(wallet.id)
    }

    if (output.categories.any { it.id == entry.categoryId }) {
        state.update { withCategory(entry.categoryId) }
    }

    val tagId = output.tags.firstOrNull { it.id == entry.tagId && it.archivedAt == null }?.id

    state.update {
        copy(
            tagId = tagId,
            memo = entry.memo?.takeIf { it.isNotEmpty() } ?: memo,
        )
    }

    state.setAmount(entry.amount)
    state.focus(EntryModel.Field.amount)
}

fun EntryModel.applyTransfer(entry: Entry) {
    state.update {
        copy(
            walletId = entry.walletId,
            toWalletId = entry.toWalletId,
            billMonth = null,
        )
    }

    state.setAmount(entry.amount)
    state.setFee(output.fee(of = entry))
    state.focus(EntryModel.Field.amount)
}

val EntryModelOutput.recentEntries: List<Entry>
    get() {
        if (state.fields.form.type == Entry.Kind.transfer) {
            return emptyList()
        }

        val shown = categories.map { it.id }.toSet()

        val seen = templates
            .map { recentKey(categoryId = it.categoryId, amount = it.amount, memo = it.memo) }
            .toMutableSet()

        return (input.history?.entries ?: emptyList())
            .filter { entry ->
                entry.type == state.fields.form.type &&
                    entry.recurringId == null &&
                    entry.transferId == null &&
                    entry.id != input.editingId &&
                    entry.categoryId in shown
            }.sortedByDescending { it.createdAt }
            .filter { entry ->
                seen.add(
                    recentKey(
                        categoryId = entry.categoryId,
                        amount = entry.amount,
                        memo = entry.memo,
                    ),
                )
            }.take(recentEntryLimit)
    }

val EntryModelOutput.recentTransfers: List<Entry>
    get() {
        if (state.fields.form.type != Entry.Kind.transfer) {
            return emptyList()
        }

        val shown = wallets.map { it.id }.toSet()
        val fees = feesByTransfer
        val seen = mutableSetOf<String>()

        return (input.history?.entries ?: emptyList())
            .filter { entry ->
                entry.type == Entry.Kind.transfer &&
                    entry.recurringId == null &&
                    entry.id != input.editingId &&
                    entry.walletId in shown &&
                    entry.toWalletId in shown
            }.sortedByDescending { it.createdAt }
            .filter { entry ->
                seen.add(
                    "${entry.walletId}>${entry.toWalletId}>${entry.amount}>${fees[entry.id] ?: 0}",
                )
            }.take(recentTransferLimit)
    }

val EntryModelOutput.feeChoices: List<Int>
    get() {
        val used = (input.history?.entries ?: emptyList())
            .filter { it.transferId != null }
            .sortedByDescending { it.createdAt }
            .map { it.amount }

        return (used + FeeChoiceRow.defaultChoices)
            .distinct()
            .take(FeeChoiceRow.defaultChoices.size)
    }

fun EntryModelOutput.fee(of: Entry): Int = (input.history?.entries ?: emptyList())
    .firstOrNull { it.transferId == of.id }
    ?.amount ?: 0

val EntryModelOutput.hasRecent: Boolean
    get() = if (state.fields.form.type == Entry.Kind.transfer) {
        recentTransfers.isNotEmpty()
    } else {
        templates.isNotEmpty() || recentEntries.isNotEmpty()
    }

private val EntryModelOutput.feesByTransfer: Map<Identifier<Entry>, Int>
    get() = (input.history?.entries ?: emptyList())
        .mapNotNull { entry -> entry.transferId?.let { it to entry.amount } }
        .reversed()
        .toMap()

private fun recentKey(
    categoryId: Identifier<EntryCategory>?,
    amount: Int?,
    memo: String?,
): String = "${categoryId ?: ""}>${amount ?: ""}>${memo ?: ""}"
