package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import com.yossibank.kakeibot.core.concepts.date.HolidayShift
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.featuremodels.support.modelTest
import org.junit.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class RecurringEditModelSavedTest {
    @Test
    fun keepsTypedValuesWhenRestored() = modelTest(today = "2026-10-17") { setup ->
        val model = RecurringEditModel(
            parts = setup.parts,
            today = setup.today,
            type = Entry.Kind.expense,
        )

        model.load()
        model.state.update { copy(memo = "家賃", day = 27, remindDaysBefore = 3) }
        model.state.choose(HolidayShift.previous)
        model.state.press(AmountCalculator.Key.Digit(7))
        model.state.press(AmountCalculator.Key.Digit(8))
        model.state.press(AmountCalculator.Key.DoubleZero)

        val restored = RecurringEditModel(
            parts = setup.parts,
            today = setup.today,
            type = Entry.Kind.expense,
            saved = model.saved(),
        )

        restored.load()

        assertEquals(model.state.fields, restored.state.fields)
        assertEquals(7800, restored.output.amount)
        assertEquals(model.state.repayment, restored.state.repayment)
        assertTrue(restored.flow.output.isChanged)
    }
}
