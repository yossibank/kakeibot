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

    var rounds: Rounds by mutableStateOf(Rounds())
        private set

    class Notices(
        wait: ScreenWait,
    ) {
        val result = UndoNotice<EntryVoiceResult>(wait)
    }

    data class Rounds(
        val starts: Int = 0,
        val ends: Int = 0,
    ) {
        fun started(): Rounds = copy(starts = starts + 1)

        fun ended(): Rounds = copy(ends = ends + 1)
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
