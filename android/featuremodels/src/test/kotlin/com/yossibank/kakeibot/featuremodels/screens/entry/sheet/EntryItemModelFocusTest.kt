package com.yossibank.kakeibot.featuremodels.screens.entry.sheet

import com.yossibank.kakeibot.featuremodels.screens.entry.model.addItem
import com.yossibank.kakeibot.featuremodels.screens.entry.model.item
import com.yossibank.kakeibot.featuremodels.screens.entry.model.loadedModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.newItemModel
import com.yossibank.kakeibot.featuremodels.support.modelTest
import org.junit.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class EntryItemModelFocusTest {
    @Test
    fun remembersBlankNameSubmissionUntilTaken() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()

        items.startAdding(entry)
        items.submitName(entry)
        val blank = items.takeNameSubmission()
        val taken = items.takeNameSubmission()
        items.state.setName("パン")
        items.submitName(entry)

        assertTrue(blank)
        assertFalse(taken)
        assertEquals(EntryItemModel.Step.amount, items.state.presented.step)
        assertFalse(items.takeNameSubmission())
    }

    @Test
    fun asksToScrollOnlyToExistingRows() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))

        items.scroll(index = 3, entry = entry)
        val missing = items.state.outcome.value
        items.scroll(index = 0, entry = entry)
        val first = items.state.outcome.count
        items.scroll(index = 0, entry = entry)

        assertNull(missing)
        assertEquals(EntryItemModel.ScrollTarget.Row(0), items.state.outcome.value)
        assertNotEquals(first, items.state.outcome.count)
    }
}
