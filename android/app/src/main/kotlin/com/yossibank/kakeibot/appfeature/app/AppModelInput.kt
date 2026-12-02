package com.yossibank.kakeibot.appfeature.app

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.theme.ThemeLook
import com.yossibank.kakeibot.core.concepts.theme.ThemeStyle

class AppModelInput(
    today: LocalDate,
) {
    var today: LocalDate by mutableStateOf(today)
        private set

    var look: ThemeLook by mutableStateOf(ThemeLook.followsDevice)
        private set

    var style: ThemeStyle by mutableStateOf(ThemeStyle.standard)
        private set

    fun receive(today: LocalDate) {
        this.today = today
    }

    fun receive(look: ThemeLook) {
        this.look = look
    }

    fun receive(style: ThemeStyle) {
        this.style = style
    }
}
