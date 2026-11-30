package com.yossibank.kakeibot.features.screens.settings.templates

import androidx.compose.runtime.Composable
import androidx.compose.runtime.saveable.Saver
import androidx.compose.runtime.saveable.rememberSaveable
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplateDraft
import com.yossibank.kakeibot.featuremodels.screens.settings.templates.TemplateEditModel
import com.yossibank.kakeibot.featuremodels.screens.settings.templates.saved
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts

@Composable
internal fun rememberTemplateEditModel(
    parts: ScreenParts,
    draft: EntryTemplateDraft,
): TemplateEditModel {
    val saver = Saver<TemplateEditModel, String>(
        save = { it.saved() },
        restore = {
            TemplateEditModel(
                parts = parts,
                draft = draft,
                saved = it,
            )
        },
    )

    return rememberSaveable(parts, draft, saver = saver) {
        TemplateEditModel(
            parts = parts,
            draft = draft,
        )
    }
}
