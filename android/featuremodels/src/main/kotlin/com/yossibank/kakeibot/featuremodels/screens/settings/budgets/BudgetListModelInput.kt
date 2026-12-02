package com.yossibank.kakeibot.featuremodels.screens.settings.budgets

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.setting.SettingsScreen
import com.yossibank.kakeibot.featuremodels.shared.settingsparts.hint.SettingsFoldInput
import com.yossibank.kakeibot.store.queries.types.CategoryList
import com.yossibank.kakeibot.store.queries.types.MonthOverview

class BudgetListModelInput(
    today: LocalDate,
) {
    var today: LocalDate by mutableStateOf(today)
        internal set

    var overview: MonthOverview? by mutableStateOf(null)
        internal set

    var categoryList: CategoryList? by mutableStateOf(null)
        internal set

    val hint = SettingsFoldInput.hint(SettingsScreen.budgets)
}
