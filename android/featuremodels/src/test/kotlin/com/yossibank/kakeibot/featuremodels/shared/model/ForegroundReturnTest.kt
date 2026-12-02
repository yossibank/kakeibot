package com.yossibank.kakeibot.featuremodels.shared.model

import org.junit.Test
import kotlin.test.assertEquals

class ForegroundReturnTest {
    @Test
    fun detectsForegroundAfterInactive() {
        val foreground = ForegroundReturn()

        val results = listOf(
            foreground.receive(ForegroundReturn.Phase.inactive),
            foreground.receive(ForegroundReturn.Phase.active),
            foreground.receive(ForegroundReturn.Phase.background),
            foreground.receive(ForegroundReturn.Phase.inactive),
            foreground.receive(ForegroundReturn.Phase.active),
            foreground.receive(ForegroundReturn.Phase.active),
        )

        assertEquals(listOf(false, false, false, false, true, false), results)
    }
}
