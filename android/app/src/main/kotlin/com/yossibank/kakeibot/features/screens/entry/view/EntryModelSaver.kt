package com.yossibank.kakeibot.features.screens.entry.view

import androidx.compose.runtime.Composable
import androidx.compose.runtime.saveable.Saver
import androidx.compose.runtime.saveable.rememberSaveable
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.saved
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts

@Composable
internal fun rememberEntryModel(
    parts: ScreenParts,
    today: LocalDate,
    editing: Identifier<Entry>?,
    date: LocalDate?,
): EntryModel {
    val saver = Saver<EntryModel, String>(
        save = { it.saved() },
        restore = {
            EntryModel(
                parts = parts,
                today = today,
                editing = editing,
                date = date ?: today,
                saved = it,
            )
        },
    )

    return rememberSaveable(parts, editing, date, saver = saver) {
        EntryModel(
            parts = parts,
            today = today,
            editing = editing,
            date = date ?: today,
        )
    }
}
