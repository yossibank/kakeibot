package com.yossibank.kakeibot.featuremodels.screens.entry.voice

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait
import com.yossibank.kakeibot.featuremodels.shared.model.UndoNotice

class EntryVoiceFlowState(
    wait: ScreenWait,
) {
    val notices = Notices(wait)

    var phase: EntryVoiceFlow.Phase by mutableStateOf(EntryVoiceFlow.Phase.Idle)
        private set

    var rounds: EntryVoiceFlow.Rounds by mutableStateOf(EntryVoiceFlow.Rounds())
        private set

    class Notices(
        wait: ScreenWait,
    ) {
        val result = UndoNotice<EntryVoiceResult>(wait)
    }

    fun start() {
        phase = EntryVoiceFlow.Phase.Listening()
        rounds = rounds.started()
    }

    fun finish(transcript: String) {
        phase = EntryVoiceFlow.Phase.Reading(transcript = transcript)
        rounds = rounds.ended()
    }

    fun countEnd() {
        rounds = rounds.ended()
    }

    fun move(to: EntryVoiceFlow.Phase) {
        phase = to
    }
}
