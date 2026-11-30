package com.yossibank.kakeibot.appfeature.app

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue

class AppModelState {
    var launch: AppModel.Launch by mutableStateOf(AppModel.Launch.Opening)
        private set

    fun move(to: AppModel.Launch) {
        launch = to
    }
}
