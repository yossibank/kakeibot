package com.yossibank.kakeibot.features.screens.settings.recurring

import androidx.compose.runtime.Composable
import androidx.compose.runtime.saveable.Saver
import androidx.compose.runtime.saveable.rememberSaveable
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.screens.settings.recurring.RecurringEditModel
import com.yossibank.kakeibot.featuremodels.screens.settings.recurring.saved
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.notification.NotificationPermission

@Composable
internal fun rememberRecurringEditModel(
    parts: ScreenParts,
    today: LocalDate,
    type: Entry.Kind,
    editingId: Identifier<Recurring>?,
    permission: NotificationPermission,
): RecurringEditModel {
    val saver = Saver<RecurringEditModel, String>(
        save = { it.saved() },
        restore = {
            RecurringEditModel(
                parts = parts,
                today = today,
                type = type,
                editingId = editingId,
                permission = permission,
                saved = it,
            )
        },
    )

    return rememberSaveable(parts, editingId, saver = saver) {
        RecurringEditModel(
            parts = parts,
            today = today,
            type = type,
            editingId = editingId,
            permission = permission,
        )
    }
}
