package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.category.EntryCategory
import com.yossibank.kakeibot.core.concepts.category.EntryTag
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.EntryDraft
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplate
import com.yossibank.kakeibot.core.concepts.icon.Icon
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.concepts.recurring.billChoiceCount
import com.yossibank.kakeibot.core.concepts.recurring.billDates
import com.yossibank.kakeibot.core.concepts.recurring.cardBill
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask

internal data class EntrySnapshot(
    val form: EntryForm,
    val calculator: AmountCalculator,
    val feeCalculator: AmountCalculator,
)

val EntryModelOutput.templates: List<EntryTemplate>
    get() = input.allTemplates.filter { it.type == state.fields.form.type }

val EntryModelOutput.tags: List<EntryTag>
    get() = allTags.filter { tag ->
        tag.categoryId == state.fields.form.categoryId &&
            (tag.archivedAt == null || tag.id == state.fields.form.tagId)
    }

val EntryModelOutput.categories: List<EntryCategory>
    get() = categories(of = state.fields.form.type, walletId = state.fields.form.walletId)

val EntryModelOutput.isChanged: Boolean
    get() = input.baseline?.let { it != snapshot } ?: false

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

val EntryModelOutput.category: EntryCategory?
    get() = categories.firstOrNull { it.id == state.fields.form.categoryId }

val EntryModelOutput.wallet: Wallet?
    get() = wallets.firstOrNull { it.id == state.fields.form.walletId }

val EntryModelOutput.toWallet: Wallet?
    get() = wallets.firstOrNull { it.id == state.fields.form.toWalletId }

fun EntryModelOutput.icon(of: Identifier<Icon>): Icon? = input.options?.icons?.get(of)

fun EntryModelOutput.category(of: Identifier<EntryCategory>?): EntryCategory? =
    allCategories.firstOrNull { it.id == of }

fun EntryModelOutput.wallet(of: Identifier<Wallet>?): Wallet? = wallets.firstOrNull { it.id == of }

internal val EntryModelOutput.usualWalletId: Identifier<Wallet>?
    get() {
        val type = state.fields.form.type

        val recent = input.history?.entries.orEmpty()
            .filter { it.type == type && type != Entry.Kind.transfer && it.transferId == null }
            .maxByOrNull { it.createdAt }
            ?.walletId

        return if (wallets.any { it.id == recent }) recent else wallets.firstOrNull()?.id
    }

internal val EntryModelOutput.allTags: List<EntryTag>
    get() = (input.options?.tags ?: emptyList()) + (input.options?.sharedTags ?: emptyList())

internal val EntryModelOutput.draft: EntryDraft?
    get() = state.fields.form.draft(
        amount = amount,
        fee = fee,
        templates = input.allTemplates,
        includesItems = showsItems,
        hasBillChoices = hasBillChoices,
    )

internal val EntryModelOutput.billRecurring: Recurring?
    get() {
        val walletId = state.fields.form.walletId

        if (state.fields.form.type == Entry.Kind.transfer || walletId == null) {
            return null
        }

        return input.cardBills.cardBill(paidBy = walletId)
    }

internal val EntryModelOutput.hasBillChoices: Boolean
    get() {
        val dates = billRecurring?.billDates(
            used = state.fields.form.date,
            count = Recurring.billChoiceCount,
        )

        return !dates.isNullOrEmpty()
    }

internal val EntryModelOutput.snapshot: EntrySnapshot
    get() = EntrySnapshot(
        form = state.fields.form.copy(
            templateId = null,
            categoryByType = emptyMap(),
        ),
        calculator = state.submodels.calculator,
        feeCalculator = state.submodels.feeCalculator,
    )

internal val EntryModelOutput.allCategories: List<EntryCategory>
    get() = (input.options?.expenseCategories ?: emptyList()) +
        (input.options?.incomeCategories ?: emptyList()) +
        (input.options?.sharedCategories ?: emptyList())

internal fun EntryModelOutput.categories(
    of: Entry.Kind,
    walletId: Identifier<Wallet>?,
): List<EntryCategory> {
    val offered = offeredCategories(of = of, walletId = walletId)

    if (!isEditing) {
        return offered
    }

    val kept = setOfNotNull(state.fields.form.categoryId, state.fields.form.categoryByType[of])
        .mapNotNull { input.history?.categories?.get(it) }
        .filter { category ->
            category.kind.rawValue == of.rawValue && offered.none { it.id == category.id }
        }

    return (offered + kept).sortedBy { it.sortOrder }
}

internal fun EntryModelOutput.offeredCategories(
    of: Entry.Kind,
    walletId: Identifier<Wallet>?,
): List<EntryCategory> = when (of) {
    Entry.Kind.expense -> offeredCategories(of = EntryCategory.Kind.expense, walletId = walletId)
    Entry.Kind.income -> offeredCategories(of = EntryCategory.Kind.income, walletId = walletId)
    Entry.Kind.transfer -> emptyList()
}

internal fun EntryModelOutput.message(of: EntryDraft.Problem): String = when (of) {
    EntryDraft.Problem.amountNotPositive -> "金額を入れてください"
    EntryDraft.Problem.missingCategory -> "カテゴリを選んでください"
    EntryDraft.Problem.missingDestination -> "振替先を選んでください"
    EntryDraft.Problem.sameWallet -> "振替元と振替先を別にしてください"
    else -> ModelTask.saveFailed
}

private fun EntryModelOutput.offeredCategories(
    of: EntryCategory.Kind,
    walletId: Identifier<Wallet>?,
): List<EntryCategory> {
    val shared = (input.options?.sharedCategories ?: emptyList()).filter { category ->
        category.walletId != null && category.walletId == walletId
    }

    if (shared.isNotEmpty()) {
        return shared.filter { it.kind == of }
    }

    return when (of) {
        EntryCategory.Kind.expense -> input.options?.expenseCategories ?: emptyList()
        EntryCategory.Kind.income -> input.options?.incomeCategories ?: emptyList()
    }
}
