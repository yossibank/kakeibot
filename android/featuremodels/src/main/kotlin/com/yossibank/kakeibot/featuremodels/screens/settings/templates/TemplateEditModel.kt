package com.yossibank.kakeibot.featuremodels.screens.settings.templates

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplate
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplateDraft
import com.yossibank.kakeibot.featuremodels.shared.model.EditFlow
import com.yossibank.kakeibot.featuremodels.shared.model.EditFlowSource
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenClock
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenPerforming
import com.yossibank.kakeibot.store.database.AppDatabase
import com.yossibank.kakeibot.store.queries.methods.entryOptions
import com.yossibank.kakeibot.store.queries.methods.recurrings
import com.yossibank.kakeibot.store.writes.methods.saveTemplate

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
}
