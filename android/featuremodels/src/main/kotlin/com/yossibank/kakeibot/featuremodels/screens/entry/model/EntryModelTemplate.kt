package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplate
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplateDraft
import com.yossibank.kakeibot.core.concepts.recurring.billMonth
import com.yossibank.kakeibot.core.concepts.recurring.cardBill

fun EntryModel.apply(template: EntryTemplate) {
    select(template.type)

    val tagId = output.allTags.firstOrNull { it.id == template.tagId && it.archivedAt == null }?.id

    val billMonth = input.cardBills
        .cardBill(paidBy = template.walletId)
        ?.billMonth(used = state.fields.form.date, shift = template.billShift)

    state.update { withCategory(template.categoryId).copy(tagId = tagId) }
    setWallet(template.walletId)

    state.update {
        copy(
            memo = template.memo?.takeIf { it.isNotEmpty() } ?: memo,
            billMonth = billMonth,
            templateId = template.id,
        )
    }

    template.amount?.let(state::setAmount)
    state.focus(EntryModel.Field.amount)
}

fun EntryModelOutput.newTemplateDraft(): EntryTemplateDraft = EntryTemplateDraft(
    name = "",
    type = if (state.fields.form.type ==
        Entry.Kind.income
    ) {
        Entry.Kind.income
    } else {
        Entry.Kind.expense
    },
    amount = amount.takeIf { it > 0 },
    categoryId = state.fields.form.categoryId,
    tagId = state.fields.form.tagId,
    walletId = state.fields.form.walletId,
    memo = state.fields.form.memo,
)

suspend fun EntryModel.receiveTemplate() {
    val overlay = state.presented.overlay
    (overlay.current as? EntryModel.Overlay.Template)?.let(overlay::close)
    reloadTemplates()
}
