package com.yossibank.kakeibot.featuremodels.screens.settings.menu

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait

class SettingsMenuModelState(
    screen: SettingsMenuModel.Screen,
    wait: ScreenWait,
) {
    val notices = Notices(wait)
    val task = ModelTask(notices.error)

    var screen: SettingsMenuModel.Screen by mutableStateOf(screen)
        private set

    class Notices(
        wait: ScreenWait,
    ) {
        val error = ErrorNotice(wait)
    }

    fun open(screen: SettingsMenuModel.Screen) {
        this.screen = screen
    }
}
