package com.yossibank.kakeibot.featuremodels.screens.tabs.home.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.featuremodels.shared.model.Loadable
import com.yossibank.kakeibot.store.queries.types.MonthOverview

class HomeModelInput(
    today: LocalDate,
) {
    var today: LocalDate by mutableStateOf(today)
        internal set

    internal var overview: Loadable<MonthOverview> by mutableStateOf(Loadable.Loading)
}
