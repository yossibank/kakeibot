package com.yossibank.kakeibot.featuremodels.screens.tabs.assets.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait

class AssetsModelState(
    wait: ScreenWait,
) {
    val notices = Notices(wait)
    val task = ModelTask(notices.error)

    class Notices(
        wait: ScreenWait,
    ) {
        val error = ErrorNotice(wait)
    }
}
