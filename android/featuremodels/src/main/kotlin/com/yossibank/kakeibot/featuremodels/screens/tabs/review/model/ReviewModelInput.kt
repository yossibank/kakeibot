package com.yossibank.kakeibot.featuremodels.screens.tabs.review.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.date.MonthStartDay
import com.yossibank.kakeibot.core.concepts.date.Weekday
import com.yossibank.kakeibot.core.concepts.review.ReviewKind
import com.yossibank.kakeibot.core.concepts.review.ReviewPeriod
import com.yossibank.kakeibot.featuremodels.shared.model.Loadable
import com.yossibank.kakeibot.store.queries.types.EntryList

class ReviewModelInput(
    today: LocalDate,
) {
    var today: LocalDate by mutableStateOf(today)
        internal set

    var scale: ReviewPeriod.Scale by mutableStateOf(ReviewPeriod.Scale.month)
        internal set

    var kind: ReviewKind by mutableStateOf(ReviewKind.expense)
        internal set

    var list: Loadable<EntryList> by mutableStateOf(Loadable.Loading)
        internal set

    var monthStartDay: MonthStartDay by mutableStateOf(MonthStartDay.first)
        internal set

    var weekStart: Weekday by mutableStateOf(Weekday.sunday)
        internal set
}
