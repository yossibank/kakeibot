package com.yossibank.kakeibot.featuremodels.screens.main

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.ForegroundReturn
import com.yossibank.kakeibot.featuremodels.shared.model.ObservationRound
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenEditable
import com.yossibank.kakeibot.featuremodels.shared.model.Shown

class MainModelState(
    tabs: MainModel.TabSelection,
    sheet: MainModel.Sheet?,
) {
    val presented = Presented(sheet)
    val notices = Notices()

    var tabs: MainModel.TabSelection by mutableStateOf(tabs)
        private set

    val observation = ObservationRound()

    private val foreground = ForegroundReturn()

    class Presented(
        sheet: MainModel.Sheet?,
    ) : ScreenEditable {
        val sheet = Shown(sheet)

        private var settingsRound = 0

        internal fun openSettings(recurring: Identifier<Recurring>) {
            settingsRound += 1

            sheet.show(
                MainModel.Sheet.Settings(
                    recurring = recurring,
                    round = settingsRound,
                ),
            )
        }
    }

    class Notices {
        var round: Int by mutableIntStateOf(0)
            private set

        fun next() {
            round += 1
        }
    }

    fun select(tab: MainModel.Tab) {
        tabs = tabs.selected(tab)
    }

    fun restartObservation() {
        observation.restart()
    }

    fun changeScene(to: ForegroundReturn.Phase) {
        if (foreground.receive(to)) {
            restartObservation()
        }
    }

    fun hideTabNotices() {
        notices.next()
    }

    internal fun openSettings(recurring: Identifier<Recurring>) {
        presented.openSettings(recurring)
    }
}
