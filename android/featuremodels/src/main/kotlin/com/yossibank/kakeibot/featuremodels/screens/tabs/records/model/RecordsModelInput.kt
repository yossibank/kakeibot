package com.yossibank.kakeibot.featuremodels.screens.tabs.records.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.date.MonthStartDay
import com.yossibank.kakeibot.core.concepts.date.Weekday
import com.yossibank.kakeibot.core.concepts.setting.RecordsLayout
import com.yossibank.kakeibot.featuremodels.shared.model.Loadable
import com.yossibank.kakeibot.store.queries.types.EntryList

class RecordsModelInput(
    today: LocalDate,
) {
    var today: LocalDate by mutableStateOf(today)
        internal set

    internal var list: Loadable<EntryList> by mutableStateOf(Loadable.Loading)

    var monthStartDay: MonthStartDay by mutableStateOf(MonthStartDay.first)
        internal set

    var weekStart: Weekday by mutableStateOf(Weekday.sunday)
        internal set

    var layout: RecordsLayout by mutableStateOf(RecordsLayout.calendar)
        internal set
}
