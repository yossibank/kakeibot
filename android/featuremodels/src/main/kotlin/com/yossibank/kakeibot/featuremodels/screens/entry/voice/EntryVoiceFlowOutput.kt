package com.yossibank.kakeibot.featuremodels.screens.entry.voice

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue

class EntryVoiceFlowOutput(
    private val state: EntryVoiceFlowState,
) {
    val isActive: Boolean
        get() = state.phase != EntryVoiceFlow.Phase.Idle

    val listening: EntryVoiceFlow.Phase.Listening?
        get() = state.phase as? EntryVoiceFlow.Phase.Listening
}
