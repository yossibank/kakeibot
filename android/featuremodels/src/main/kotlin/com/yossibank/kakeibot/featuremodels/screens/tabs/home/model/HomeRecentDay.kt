package com.yossibank.kakeibot.featuremodels.screens.tabs.home.model

import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.featuremodels.shared.entrylist.EntryRowItem

data class HomeRecentDay(
    val date: LocalDate,
    val title: String,
    val rows: List<EntryRowItem>,
)
