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
import com.yossibank.kakeibot.featuremodels.shared.notice.EntryChange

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

    val templates: List<EntryTemplate>
        get() = input.allTemplates.filter { it.type == state.fields.form.type }

    val tags: List<EntryTag>
        get() = allTags.filter { tag ->
            tag.categoryId == state.fields.form.categoryId &&
                (tag.archivedAt == null || tag.id == state.fields.form.tagId)
        }

    val categories: List<EntryCategory>
        get() = categories(of = state.fields.form.type, walletId = state.fields.form.walletId)

    val isChanged: Boolean
        get() = input.baseline?.let { it != snapshot } ?: false

    val category: EntryCategory?
        get() = categories.firstOrNull { it.id == state.fields.form.categoryId }

    fun icon(of: Identifier<Icon>): Icon? = input.options?.icons?.get(of)

    fun category(of: Identifier<EntryCategory>?): EntryCategory? =
        allCategories.firstOrNull { it.id == of }

    internal val allTags: List<EntryTag>
        get() = (input.options?.tags ?: emptyList()) + (input.options?.sharedTags ?: emptyList())

    internal val draft: EntryDraft?
        get() = state.fields.form.draft(
            amount = amount,
            fee = fee,
            templates = input.allTemplates,
            includesItems = showsItems,
            hasBillChoices = hasBillChoices,
        )

    internal val billRecurring: Recurring?
        get() {
            val walletId = state.fields.form.walletId

            if (state.fields.form.type == Entry.Kind.transfer || walletId == null) {
                return null
            }

            return input.cardBills.cardBill(paidBy = walletId)
        }

    internal val hasBillChoices: Boolean
        get() {
            val dates = billRecurring?.billDates(
                used = state.fields.form.date,
                count = Recurring.billChoiceCount,
            )

            return !dates.isNullOrEmpty()
        }

    internal val snapshot: EntrySnapshot
        get() = EntrySnapshot(
            form = state.fields.form.copy(
                templateId = null,
                categoryByType = emptyMap(),
            ),
            calculator = state.submodels.calculator,
            feeCalculator = state.submodels.feeCalculator,
        )

    internal val allCategories: List<EntryCategory>
        get() = (input.options?.expenseCategories ?: emptyList()) +
            (input.options?.incomeCategories ?: emptyList()) +
            (input.options?.sharedCategories ?: emptyList())

    internal fun categories(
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

    internal fun offeredCategories(
        of: Entry.Kind,
        walletId: Identifier<Wallet>?,
    ): List<EntryCategory> = when (of) {
        Entry.Kind.expense -> offeredCategories(
            of = EntryCategory.Kind.expense,
            walletId = walletId,
        )

        Entry.Kind.income -> offeredCategories(of = EntryCategory.Kind.income, walletId = walletId)

        Entry.Kind.transfer -> emptyList()
    }

    internal fun message(of: EntryDraft.Problem): String = when (of) {
        EntryDraft.Problem.amountNotPositive -> "金額を入れてください"
        EntryDraft.Problem.missingCategory -> "カテゴリを選んでください"
        EntryDraft.Problem.missingDestination -> "振替先を選んでください"
        EntryDraft.Problem.sameWallet -> "振替元と振替先を別にしてください"
        else -> ModelTask.saveFailed
    }

    internal fun label(of: Entry): String = EntryChange.label(
        entry = of,
        category = { id -> allCategories.firstOrNull { it.id == id } },
        wallet = { id -> wallet(of = id) },
    )

    private fun offeredCategories(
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
}
