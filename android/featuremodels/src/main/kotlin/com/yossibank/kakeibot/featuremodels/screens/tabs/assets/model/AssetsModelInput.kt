package com.yossibank.kakeibot.featuremodels.screens.tabs.assets.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.featuremodels.shared.model.Loadable
import com.yossibank.kakeibot.store.queries.types.EntryList

class AssetsModelInput(
    today: LocalDate,
) {
    var today: LocalDate by mutableStateOf(today)
        internal set

    var list: Loadable<EntryList> by mutableStateOf(Loadable.Loading)
        internal set
}
