package com.yossibank.kakeibot.featuremodels.screens.entry.sheet

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.featuremodels.screens.entry.model.addItem
import com.yossibank.kakeibot.featuremodels.screens.entry.model.item
import com.yossibank.kakeibot.featuremodels.screens.entry.model.loadedModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.newItemModel
import com.yossibank.kakeibot.featuremodels.support.modelTest
import org.junit.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class EntryItemModelCancelledTest {
    @Test
    fun followsEditedRowWhenRowsAreRemovedAndRestored() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))
        entry.addItem(item("パン", amount = 300))
        items.edit(index = 1, entry = entry)

        items.remove(index = 0, entry = entry)
        val removed = items.state.presented.cancelled.last()
        val shifted = items.state.fields.draft.editing?.index
        items.restoreLast(entry)

        assertEquals("牛乳", removed.item.name)
        assertEquals(0, shifted)
        assertTrue(items.state.fields.draft.isEditing(1))
        assertFalse(items.output.canRestore)
        assertEquals(listOf("牛乳", "パン"), entry.state.fields.form.items.map { it.name })
    }

    @Test
    fun leavesCancelledRowsOutOfLinesAndRestoresAfterNextAdd() = modelTest(
        today = "2026-10-12",
    ) { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))
        entry.addItem(item("パン", amount = 300))

        items.remove(index = 0, entry = entry)
        val subtotal = entry.output.amount
        items.startAdding(entry)
        items.state.setName("卵")
        items.state.press(AmountCalculator.Key.Digit(9))
        items.submit(entry)
        items.state.close()
        val lines = names(items.output.lines)
        val count = items.output.cancelledCount
        items.restoreLast(entry)

        assertEquals(300, subtotal)
        assertEquals(listOf("パン", "卵"), lines)
        assertEquals(1, count)
        assertEquals(listOf("牛乳", "パン", "卵"), entry.state.fields.form.items.map { it.name })
        assertTrue(items.output.isAdded(0))
        assertEquals(EntryItemModel.ScrollTarget.Row(0), items.state.outcome.value)
    }

    @Test
    fun restoresCancelledRowsNewestFirstToTheirPlaces() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()

        for (name in listOf("牛乳", "パン", "卵", "洗剤", "弁当")) {
            entry.addItem(item(name, amount = 100))
        }

        items.remove(index = 2, entry = entry)
        items.remove(index = 0, entry = entry)
        items.remove(index = 0, entry = entry)
        items.remove(index = 1, entry = entry)
        val left = entry.state.fields.form.items.map { it.name }
        val count = items.output.cancelledCount
        items.restoreLast(entry)
        val afterFirst = entry.state.fields.form.items.map { it.name }
        items.remove(index = 0, entry = entry)
        items.restoreLast(entry)
        val afterMixed = entry.state.fields.form.items.map { it.name }
        items.restoreLast(entry)
        val afterThird = entry.state.fields.form.items.map { it.name }
        items.restoreLast(entry)
        items.restoreLast(entry)
        items.restoreLast(entry)

        assertEquals(listOf("洗剤"), left)
        assertEquals(4, count)
        assertEquals(listOf("洗剤", "弁当"), afterFirst)
        assertEquals(listOf("洗剤", "弁当"), afterMixed)
        assertEquals(listOf("パン", "洗剤", "弁当"), afterThird)
        assertEquals(
            listOf("牛乳", "パン", "卵", "洗剤", "弁当"),
            entry.state.fields.form.items.map { it.name },
        )
        assertFalse(items.output.canRestore)
    }

    @Test
    fun followsEditedRowWhileOtherRowsStayCancelled() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()

        for (name in listOf("牛乳", "パン", "卵", "洗剤")) {
            entry.addItem(item(name, amount = 100))
        }

        items.edit(index = 3, entry = entry)
        items.remove(index = 0, entry = entry)
        items.remove(index = 1, entry = entry)
        val shifted = items.state.fields.draft.editing?.index
        items.restoreLast(entry)

        assertEquals(1, shifted)
        assertTrue(items.state.fields.draft.isEditing(2))
        assertEquals(1, items.output.cancelledCount)
        assertEquals(listOf("パン", "卵", "入力中"), names(items.output.lines))
    }

    @Test
    fun closesSlipWhenEditedRowIsRemoved() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))
        items.edit(index = 0, entry = entry)

        items.remove(index = 0, entry = entry)

        assertFalse(items.state.presented.isSlipOpen)
        assertNull(items.state.fields.draft.editing)
        assertEquals(listOf("牛乳"), items.state.presented.cancelled.map { it.item.name })
    }

    @Test
    fun strikesOneRowUntilItIsRemoved() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))
        entry.addItem(item("パン", amount = 300))

        items.strike(index = 5, entry = entry)
        val missing = items.output.isStriking
        items.strike(index = 1, entry = entry)
        items.strike(index = 0, entry = entry)
        val struck = listOf(items.output.isStruck(0), items.output.isStruck(1))
        items.edit(index = 0, entry = entry)
        val editing = items.state.fields.draft.editing
        items.remove(index = 1, entry = entry)

        assertFalse(missing)
        assertEquals(listOf(false, true), struck)
        assertNull(editing)
        assertFalse(items.output.isStriking)
        assertEquals(listOf("牛乳"), entry.state.fields.form.items.map { it.name })
    }

    @Test
    fun keepsCancelledRowsWhileRowIsStruck() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))
        entry.addItem(item("パン", amount = 300))
        items.remove(index = 0, entry = entry)

        items.strike(index = 0, entry = entry)
        items.restoreLast(entry)
        val names = entry.state.fields.form.items.map { it.name }
        items.remove(index = 0, entry = entry)

        assertEquals(listOf("パン"), names)
        assertEquals(listOf("牛乳", "パン"), items.state.presented.cancelled.map { it.item.name })
        assertTrue(entry.state.fields.form.items.isEmpty())
    }

    @Test
    fun keepsRowIdsOfOtherRowsWhenRowsAreRemovedAndRestored() = modelTest(
        today = "2026-10-12",
    ) { setup ->
        val entry = setup.loadedModel()

        for (name in listOf("牛乳", "パン", "卵")) {
            entry.addItem(item(name, amount = 100))
        }

        val items = entry.newItemModel()
        val before = items.output.lines.map { it.id }

        items.remove(index = 1, entry = entry)
        val afterRemove = items.output.lines.map { it.id }
        items.restoreLast(entry)
        val afterRestore = items.output.lines.map { it.id }

        assertEquals(3, before.toSet().size)
        assertEquals(listOf(before[0], before[2]), afterRemove)
        assertEquals(before[0], afterRestore.first())
        assertEquals(before[2], afterRestore.last())
        assertFalse(afterRestore[1] in before)
        assertEquals(afterRestore[1], items.output.lineId(EntryItemModel.ScrollTarget.Row(1)))
    }

    @Test
    fun leavesItemsAloneWhenNothingIsCancelled() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))

        items.restoreLast(entry)

        assertEquals(listOf("牛乳"), entry.state.fields.form.items.map { it.name })
        assertEquals(0, items.state.outcome.count)
        assertEquals(1, items.output.lines.map { it.id }.toSet().size)
    }
}

private fun names(lines: List<EntryItemModel.Line>): List<String> = lines.map { line ->
    when (line) {
        is EntryItemModel.Line.Item -> line.item.name
        EntryItemModel.Line.Live -> "入力中"
    }
}
