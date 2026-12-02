package com.yossibank.kakeibot.featuremodels.screens.settings.templates

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplate
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplateDraft
import com.yossibank.kakeibot.featuremodels.shared.model.EditFlow
import com.yossibank.kakeibot.featuremodels.shared.model.EditFlowSource
import com.yossibank.kakeibot.featuremodels.shared.model.ModelSaved
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenClock
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenPerforming
import com.yossibank.kakeibot.featuremodels.shared.model.identifier
import com.yossibank.kakeibot.featuremodels.shared.model.savedText
import com.yossibank.kakeibot.store.database.AppDatabase
import com.yossibank.kakeibot.store.queries.methods.entryOptions
import com.yossibank.kakeibot.store.queries.methods.recurrings
import com.yossibank.kakeibot.store.writes.methods.saveTemplate
import kotlinx.serialization.Serializable

class TemplateEditModel(
    parts: ScreenParts,
    draft: EntryTemplateDraft,
    saved: String? = null,
) : ScreenPerforming {
    val state = TemplateEditModelState(draft, parts.wait)
    val input = TemplateEditModelInput().apply { restored = TemplateEditModelSaved.parse(saved) }
    val output = TemplateEditModelOutput(input, state)
    val flow = EditFlow(task = state.task, source = Source())

    private val dependencies = Dependencies(parts.database, parts.clock)

    private class Dependencies(
        val database: AppDatabase,
        val clock: ScreenClock,
    )

    private inner class Source : EditFlowSource<EntryTemplate> {
        override val isEditing: Boolean = false

        override val isChanged: Boolean
            get() = input.baseline?.let { it != output.draft } ?: false

        override val problem: String?
            get() = output.problemMessage

        override suspend fun store(): EntryTemplate? {
            val draft = output.draft

            return state.task.attempt(failure = ModelTask.saveFailed) {
                dependencies.database.saveTemplate(
                    draft = draft,
                    at = dependencies.clock.now,
                )
            }
        }
    }

    suspend fun load() {
        state.task.attempt(failure = "テンプレートを読めませんでした") {
            input.options = dependencies.database.entryOptions()
            input.cardBills = dependencies.database.recurrings()

            if (output.categories.none { it.id == state.fields.form.categoryId }) {
                state.select(output.categories.firstOrNull())
            }

            if (output.wallets.none { it.id == state.fields.form.walletId }) {
                state.update {
                    copy(
                        walletId = output.wallets.firstOrNull()?.id,
                        billShift = 0,
                    )
                }
            }

            input.baseline = output.draft
            input.restored?.let(state::restore)
            input.restored = null
        }
    }

    fun saved(): String = ModelSaved.encode(
        TemplateEditModelSaved.serializer(),
        TemplateEditModelSaved(
            form = TemplateDraftSaved(state.fields.form),
            amount = state.submodels.calculator.amount,
        ),
    )
}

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
