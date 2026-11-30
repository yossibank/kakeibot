package com.yossibank.kakeibot.featuremodels.screens.settings.templates

import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplateDraft
import com.yossibank.kakeibot.featuremodels.shared.model.ModelSaved
import com.yossibank.kakeibot.featuremodels.shared.model.identifier
import com.yossibank.kakeibot.featuremodels.shared.model.savedText
import kotlinx.serialization.Serializable

@Serializable
internal data class TemplateEditModelSaved(
    val form: TemplateDraftSaved,
    val amount: Int,
) {
    companion object {
        fun parse(text: String?): TemplateEditModelSaved? = ModelSaved.decode(serializer(), text)
    }
}

@Serializable
internal data class TemplateDraftSaved(
    val name: String,
    val type: Entry.Kind,
    val amount: Int?,
    val categoryId: String?,
    val tagId: String?,
    val walletId: String?,
    val memo: String,
    val billShift: Int,
) {
    constructor(draft: EntryTemplateDraft) : this(
        name = draft.name,
        type = draft.type,
        amount = draft.amount,
        categoryId = draft.categoryId.savedText,
        tagId = draft.tagId.savedText,
        walletId = draft.walletId.savedText,
        memo = draft.memo,
        billShift = draft.billShift,
    )

    val draft: EntryTemplateDraft
        get() = EntryTemplateDraft(
            name = name,
            type = type,
            amount = amount,
            categoryId = identifier(categoryId),
            tagId = identifier(tagId),
            walletId = identifier(walletId),
            memo = memo,
            billShift = billShift,
        )
}

fun TemplateEditModel.saved(): String = ModelSaved.encode(
    TemplateEditModelSaved.serializer(),
    TemplateEditModelSaved(
        form = TemplateDraftSaved(state.fields.form),
        amount = state.submodels.calculator.amount,
    ),
)
