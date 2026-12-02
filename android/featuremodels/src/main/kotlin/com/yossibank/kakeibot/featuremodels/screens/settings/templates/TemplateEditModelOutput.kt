package com.yossibank.kakeibot.featuremodels.screens.settings.templates

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.category.EntryCategory
import com.yossibank.kakeibot.core.concepts.category.EntryTag
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplateDraft
import com.yossibank.kakeibot.core.concepts.icon.Icon
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.concepts.recurring.cardBill
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask

class TemplateEditModelOutput(
    private val input: TemplateEditModelInput,
    private val state: TemplateEditModelState,
) {
    val billRecurring: Recurring?
        get() = input.cardBills.cardBill(paidBy = state.fields.form.walletId)

    val category: EntryCategory?
        get() = categories.firstOrNull { it.id == state.fields.form.categoryId }

    val wallet: Wallet?
        get() = wallets.firstOrNull { it.id == state.fields.form.walletId }

    val tag: EntryTag?
        get() = tags.firstOrNull { it.id == state.fields.form.tagId }

    val detail: String
        get() = listOfNotNull(category?.name, tag?.name, wallet?.name).joinToString("・")

    val amount: Int?
        get() = state.submodels.calculator.amount.takeIf { it > 0 }

    val walletTitle: String
        get() = if (state.fields.form.type == Entry.Kind.income) "入金先" else "支払い元"

    val categories: List<EntryCategory>
        get() = when (state.fields.form.type) {
            Entry.Kind.income -> input.options?.incomeCategories ?: emptyList()
            else -> input.options?.expenseCategories ?: emptyList()
        }

    val wallets: List<Wallet>
        get() = input.options?.wallets ?: emptyList()

    val tags: List<EntryTag>
        get() = (input.options?.tags ?: emptyList()).filter { tag ->
            tag.categoryId == state.fields.form.categoryId &&
                (tag.archivedAt == null || tag.id == state.fields.form.tagId)
        }

    val draft: EntryTemplateDraft
        get() = state.fields.form.copy(
            amount = amount,
            billShift = if (billRecurring == null) 0 else state.fields.form.billShift,
        )

    val problemMessage: String?
        get() = draft.problems.firstOrNull()?.let(::message)

    fun icon(of: Identifier<Icon>): Icon? = input.options?.icons?.get(of)

    private fun message(of: EntryTemplateDraft.Problem): String = when (of) {
        EntryTemplateDraft.Problem.emptyName -> "名前を入れてください"
        EntryTemplateDraft.Problem.missingCategory -> "カテゴリを選んでください"
        EntryTemplateDraft.Problem.missingWallet -> "${walletTitle}を選んでください"
        else -> ModelTask.saveFailed
    }
}
