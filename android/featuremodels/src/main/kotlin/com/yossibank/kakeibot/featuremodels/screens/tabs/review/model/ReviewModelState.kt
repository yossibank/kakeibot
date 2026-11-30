package com.yossibank.kakeibot.featuremodels.screens.tabs.review.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait

class ReviewModelState(
    wait: ScreenWait,
) {
    val notices = Notices(wait)
    val task = ModelTask(notices.error)

    var cursor: ReviewModel.PeriodCursor by mutableStateOf(ReviewModel.PeriodCursor())
        private set

    class Notices(
        wait: ScreenWait,
    ) {
        val error = ErrorNotice(wait)
    }

    fun move(count: Int) {
        cursor = cursor.moved(count)
    }

    internal fun restart() {
        cursor = cursor.restarted()
    }
}
