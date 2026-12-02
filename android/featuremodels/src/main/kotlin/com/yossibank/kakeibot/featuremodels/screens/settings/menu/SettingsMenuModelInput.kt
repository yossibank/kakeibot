package com.yossibank.kakeibot.featuremodels.screens.settings.menu

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.MonthStartDay
import com.yossibank.kakeibot.core.concepts.date.Weekday
import com.yossibank.kakeibot.core.concepts.setting.SettingsScreen
import com.yossibank.kakeibot.featuremodels.shared.settingsparts.hint.SettingsFoldInput
import com.yossibank.kakeibot.store.records.settingkeys.monthStartDay

class SettingsMenuModelInput {
    var monthStartDay: MonthStartDay by mutableStateOf(MonthStartDay.first)
        internal set

    var weekStart: Weekday by mutableStateOf(Weekday.monday)
        internal set

    var recurringCount: Int by mutableIntStateOf(0)
        internal set

    val monthStartHint = SettingsFoldInput.hint(SettingsScreen.monthStartDay)
}
