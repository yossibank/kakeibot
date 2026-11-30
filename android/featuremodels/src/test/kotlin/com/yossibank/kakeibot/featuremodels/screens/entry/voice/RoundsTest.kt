package com.yossibank.kakeibot.featuremodels.screens.entry.voice

import org.junit.Test
import kotlin.test.assertEquals

class RoundsTest {
    @Test
    fun countsStartsAndEndsApart() {
        val rounds = EntryVoiceFlowState.Rounds()
            .started()
            .ended()
            .ended()

        assertEquals(EntryVoiceFlowState.Rounds(starts = 1, ends = 2), rounds)
    }
}
