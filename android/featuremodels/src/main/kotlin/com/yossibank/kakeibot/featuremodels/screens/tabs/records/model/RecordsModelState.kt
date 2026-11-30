package com.yossibank.kakeibot.featuremodels.screens.tabs.records.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.date.YearMonth
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenEditable
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait

class RecordsModelState(
    wait: ScreenWait,
) {
    val notices = Notices(wait)
    val task = ModelTask(notices.error)

    var fields: Fields by mutableStateOf(Fields())
        private set

    var cursor: RecordsModel.MonthCursor by mutableStateOf(RecordsModel.MonthCursor())
        private set

    data class Fields(
        val selected: LocalDate? = null,
    ) : ScreenEditable

    class Notices(
        wait: ScreenWait,
    ) {
        val error = ErrorNotice(wait)
    }

    fun move(to: YearMonth) {
        cursor = cursor.moved(to)
        fields = fields.copy(selected = null)
    }

    fun select(date: LocalDate) {
        fields = fields.copy(selected = date)
    }

    internal fun openCurrentMonth() {
        cursor = cursor.current()
    }
}
