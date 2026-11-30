package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.date.MonthStartDay
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.concepts.setting.SettingsScreen
import com.yossibank.kakeibot.featuremodels.shared.settingsparts.hint.SettingsFoldInput
import com.yossibank.kakeibot.store.queries.types.EntryList

class RecurringListModelInput(
    today: LocalDate,
) {
    var today: LocalDate by mutableStateOf(today)
        internal set

    var recurrings: List<Recurring> by mutableStateOf(emptyList())
        internal set

    var list: EntryList? by mutableStateOf(null)
        internal set

    var monthStartDay: MonthStartDay by mutableStateOf(MonthStartDay.first)
        internal set

    val hint = SettingsFoldInput.hint(SettingsScreen.recurrings)
    val hiddenList = SettingsFoldInput.hiddenList(SettingsScreen.recurrings)
}
