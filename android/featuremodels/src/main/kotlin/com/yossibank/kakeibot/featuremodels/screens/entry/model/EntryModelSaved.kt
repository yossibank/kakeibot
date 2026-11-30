package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.category.EntryCategory
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.date.YearMonth
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.EntryItem
import com.yossibank.kakeibot.featuremodels.shared.model.ModelSaved
import com.yossibank.kakeibot.featuremodels.shared.model.identifier
import com.yossibank.kakeibot.featuremodels.shared.model.savedText
import kotlinx.serialization.Serializable

@Serializable
internal data class EntryModelSaved(
    val form: EntryFormSaved,
    val amount: Int,
    val fee: Int,
) {
    companion object {
        fun parse(text: String?): EntryModelSaved? = ModelSaved.decode(serializer(), text)
    }
}

@Serializable
internal data class EntryFormSaved(
    val date: LocalDate,
    val type: Entry.Kind,
    val categoryId: String?,
    val tagId: String?,
    val walletId: String?,
    val toWalletId: String?,
    val memo: String,
    val billMonth: YearMonth?,
    val items: List<EntryItemSaved>,
    val taxIncluded: Boolean,
    val templateId: String?,
    val categoryByType: Map<Entry.Kind, String>,
) {
    constructor(form: EntryForm) : this(
        date = form.date,
        type = form.type,
        categoryId = form.categoryId.savedText,
        tagId = form.tagId.savedText,
        walletId = form.walletId.savedText,
        toWalletId = form.toWalletId.savedText,
        memo = form.memo,
        billMonth = form.billMonth,
        items = form.items.map(::EntryItemSaved),
        taxIncluded = form.taxIncluded,
        templateId = form.templateId.savedText,
        categoryByType = form.categoryByType.mapValues { it.value.toString() },
    )

    val form: EntryForm
        get() = EntryForm(
            date = date,
            type = type,
            categoryId = identifier(categoryId),
            tagId = identifier(tagId),
            walletId = identifier(walletId),
            toWalletId = identifier(toWalletId),
            memo = memo,
            billMonth = billMonth,
            items = items.map { it.draft },
            taxIncluded = taxIncluded,
            templateId = identifier(templateId),
            categoryByType = categoryByType.mapNotNull { (type, id) ->
                identifier<EntryCategory>(id)?.let { type to it }
            }.toMap(),
        )
}

@Serializable
internal data class EntryItemSaved(
    val name: String,
    val quantity: Int,
    val amount: Int,
    val taxRate: AmountCalculator.TaxRate?,
    val readName: String?,
) {
    constructor(draft: EntryItem.Draft) : this(
        name = draft.name,
        quantity = draft.quantity,
        amount = draft.amount,
        taxRate = draft.taxRate,
        readName = draft.readName,
    )

    val draft: EntryItem.Draft
        get() = EntryItem.Draft(
            name = name,
            quantity = quantity,
            amount = amount,
            taxRate = taxRate,
            readName = readName,
        )
}

fun EntryModel.saved(): String = ModelSaved.encode(
    EntryModelSaved.serializer(),
    EntryModelSaved(
        form = EntryFormSaved(state.fields.form),
        amount = state.submodels.calculator.amount,
        fee = state.submodels.feeCalculator.amount,
    ),
)

internal fun EntryModel.restore() {
    val restored = input.restored ?: return

    input.restored = null

    state.load(
        form = restored.form.form,
        amount = restored.amount,
        fee = restored.fee,
    )
}
