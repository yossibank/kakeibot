package com.yossibank.kakeibot.featuremodels.screens.entry.sheet

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.addItem
import com.yossibank.kakeibot.featuremodels.screens.entry.model.item
import com.yossibank.kakeibot.featuremodels.screens.entry.model.loadedModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.newItemModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.press
import com.yossibank.kakeibot.featuremodels.screens.entry.model.setTaxIncluded
import com.yossibank.kakeibot.featuremodels.support.modelTest
import org.junit.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotEquals
import kotlin.test.assertNotSame
import kotlin.test.assertNull
import kotlin.test.assertTrue

class EntryItemModelTest {
    @Test
    fun startsNextDraftWithLastTaxRate() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        items.startAdding(entry)
        entry.addItem(item("牛乳", amount = 200, taxRate = AmountCalculator.TaxRate.reduced))
        items.state.setName("パン")

        items.reset(entry)

        val draft = items.state.fields.draft
        assertTrue(items.state.presented.isSlipOpen)
        assertTrue(draft.name.isEmpty())
        assertEquals(AmountCalculator.TaxRate.reduced, draft.taxRate)
        assertNull(draft.editing)
    }

    @Test
    fun fillsDraftFromEditedItem() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        val reduced = AmountCalculator.TaxRate.reduced
        entry.addItem(item("卵", amount = 600, quantity = 3, taxRate = reduced))

        items.edit(index = 0, entry = entry)

        val draft = items.state.fields.draft
        assertEquals("卵", draft.name)
        assertEquals(200, draft.unit.amount)
        assertEquals(3, draft.quantityValue)
        assertEquals(reduced, draft.taxRate)
        assertEquals(0, draft.editing?.index)
        assertTrue(draft.canSubmit)
        assertTrue(items.state.presented.isSlipOpen)
        assertEquals(EntryItemModel.Step.amount, items.state.presented.step)
    }

    @Test
    fun keepsReadAmountUntilPriceChanges() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("割引セット", amount = 100, quantity = 3))

        items.edit(index = 0, entry = entry)
        val keptQuantity = items.state.fields.draft.lineQuantity
        val keptAmount = items.state.fields.draft.lineAmount
        items.state.press(AmountCalculator.Key.Digit(5))

        assertEquals(3, keptQuantity)
        assertEquals(100L, keptAmount)
        assertEquals(1, items.state.fields.draft.lineQuantity)
        assertEquals(5L, items.state.fields.draft.lineAmount)
    }

    @Test
    fun addsItemFromDraft() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        items.state.setName(" パン ")
        items.state.select(taxRate = AmountCalculator.TaxRate.standard)
        items.state.press(AmountCalculator.Key.Digit(2))
        items.state.press(AmountCalculator.Key.DoubleZero)

        items.submit(entry)

        val expected = item("パン", amount = 200, taxRate = AmountCalculator.TaxRate.standard)

        assertEquals(listOf(expected), entry.state.fields.form.items)
        assertTrue(items.state.fields.draft.name.isEmpty())
    }

    @Test
    fun turnsDiscountNegative() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        items.state.setName("値引")
        items.state.press(AmountCalculator.Key.Digit(5))
        items.state.press(AmountCalculator.Key.DoubleZero)

        items.state.toggleDiscount()

        assertTrue(items.state.fields.draft.isDiscount)
        assertEquals(-500L, items.state.fields.draft.lineAmount)
    }

    @Test
    fun refusesDraftWithoutNameOrPrice() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()

        items.state.setName("  ")
        items.state.press(AmountCalculator.Key.Digit(5))
        val unnamed = items.output.canSubmit
        items.reset(entry)
        items.state.setName("パン")
        val unpriced = items.output.canSubmit
        items.state.press(AmountCalculator.Key.Digit(5))

        assertFalse(unnamed)
        assertFalse(unpriced)
        assertTrue(items.output.canSubmit)
    }

    @Test
    fun updatesEditedItem() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))
        entry.addItem(item("パン", amount = 300))
        items.edit(index = 1, entry = entry)
        items.state.setName("食パン")
        items.state.press(AmountCalculator.Key.Clear)
        items.state.press(AmountCalculator.Key.Digit(1))
        items.state.press(AmountCalculator.Key.Digit(5))
        items.state.press(AmountCalculator.Key.Digit(0))

        items.submit(entry)

        assertEquals(listOf("牛乳", "食パン"), entry.state.fields.form.items.map { it.name })
        assertEquals(listOf(200, 150), entry.state.fields.form.items.map { it.amount })
        assertTrue(items.state.presented.isSlipOpen)
    }

    @Test
    fun movesBetweenNameAndAmountSteps() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()

        items.startAdding(entry)
        items.showAmount(entry)
        val unnamed = items.state.presented.step
        items.state.setName("パン")
        items.showAmount(entry)
        val named = items.state.presented.step
        items.showName()

        assertTrue(items.state.presented.isSlipOpen)
        assertEquals(EntryItemModel.Step.itemName, unnamed)
        assertEquals(EntryItemModel.Step.amount, named)
        assertEquals(EntryItemModel.Step.itemName, items.state.presented.step)
        assertEquals(listOf(EntryItemModel.Line.Live), items.output.lines)
    }

    @Test
    fun showsAmountOnlyAfterName() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))

        items.startAdding(entry)
        val blank = items.output.canShowAmount
        items.state.setName("パン")
        val named = items.output.canShowAmount
        items.edit(index = 0, entry = entry)
        items.showName()
        items.state.setName("")

        assertFalse(blank)
        assertTrue(named)
        assertFalse(items.output.canShowAmount)
    }

    @Test
    fun startsNextNameStepAfterAdding() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        items.startAdding(entry)
        items.choose("パン", entry)
        items.state.press(AmountCalculator.Key.Digit(3))
        items.state.press(AmountCalculator.Key.DoubleZero)

        items.submit(entry)
        val added = items.output.isAdded(0)
        setup.wait.advance(by = EntryItemModel.addedDuration)

        assertTrue(added)
        assertFalse(items.output.isAdded(0))
        assertTrue(items.state.presented.isSlipOpen)
        assertEquals(EntryItemModel.Step.itemName, items.state.presented.step)
        assertTrue(items.state.fields.draft.name.isEmpty())
        assertEquals(EntryItemModel.ScrollTarget.Live, items.state.outcome.value)
        assertEquals(listOf(300), entry.state.fields.form.items.map { it.amount })
    }

    @Test
    fun countsDraftAndTaxInLiveTotal() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200, taxRate = AmountCalculator.TaxRate.reduced))
        items.startAdding(entry)
        items.state.setName("洗剤")
        val unpriced = items.output.liveTotal to items.output.liveCount
        items.state.press(AmountCalculator.Key.Digit(3))
        items.state.press(AmountCalculator.Key.DoubleZero)
        items.changeQuantity(1)
        items.state.select(taxRate = AmountCalculator.TaxRate.standard)
        val adding = items.output.liveTotal to items.output.liveCount
        items.submit(entry)
        val added = entry.output.amount
        items.edit(index = 0, entry = entry)
        items.changeQuantity(2)
        val editing = items.output.liveTotal to items.output.liveCount
        items.submit(entry)

        assertEquals(216L to 1, unpriced)
        assertEquals(876L to 3, adding)
        assertEquals(876, added)
        assertEquals(1308L to 5, editing)
        assertEquals(1308, entry.output.amount)
    }

    @Test
    fun matchesClosedTotalWhenTaxIsIncluded() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.setTaxIncluded(true)
        entry.addItem(item("牛乳", amount = 216, taxRate = AmountCalculator.TaxRate.reduced))
        items.startAdding(entry)
        items.state.setName("洗剤")
        items.state.press(AmountCalculator.Key.Digit(3))
        items.state.press(AmountCalculator.Key.Digit(3))
        items.state.press(AmountCalculator.Key.Digit(0))
        items.state.select(taxRate = AmountCalculator.TaxRate.standard)
        val live = items.output.liveTotal
        items.submit(entry)

        assertEquals(546L, live)
        assertEquals(546, entry.output.amount)
    }

    @Test
    fun keepsEnteredAmountAsLiveTotalWhenItDiffersFromItems() = modelTest(
        today = "2026-10-12",
    ) { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))
        entry.press(9)
        val entered = entry.output.amount
        items.startAdding(entry)
        items.state.setName("パン")
        items.state.press(AmountCalculator.Key.Digit(3))
        val live = items.output.liveTotal
        items.submit(entry)

        assertNotEquals(200, entered)
        assertEquals(entered.toLong(), live)
        assertEquals(entered, entry.output.amount)
    }

    @Test
    fun setsTaxRateAndKeepsQuantityAboveZero() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()

        items.state.select(taxRate = AmountCalculator.TaxRate.standard)
        val rated = items.state.fields.draft.taxRate
        items.state.select(taxRate = null)
        items.changeQuantity(-3)

        assertEquals(AmountCalculator.TaxRate.standard, rated)
        assertNull(items.state.fields.draft.taxRate)
        assertEquals(1, items.state.fields.draft.quantityValue)
    }

    @Test
    fun marksReducedItemsOnlyWhenRatesAreMixed() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200, taxRate = AmountCalculator.TaxRate.reduced))
        val single = items.output.marksReduced
        entry.addItem(item("洗剤", amount = 400, taxRate = AmountCalculator.TaxRate.standard))

        assertFalse(single)
        assertTrue(items.output.marksReduced)
        assertTrue(items.output.isReduced(entry.state.fields.form.items[0]))
        assertFalse(items.output.isReduced(entry.state.fields.form.items[1]))
    }

    @Test
    fun showsBreakdownOnlyWhileNotInputting() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))

        val closed = items.output.showsBreakdown
        items.state.presented.toggleBreakdown()
        val opened = items.output.showsBreakdown
        items.startAdding(entry)

        assertFalse(closed)
        assertTrue(opened)
        assertFalse(items.output.showsBreakdown)
    }

    @Test
    fun finishAddsReadyDraftAndAsksBeforeDroppingUnfinishedOne() = modelTest(
        today = "2026-10-12",
    ) { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()

        items.startAdding(entry)
        val blank = items.finish(entry)
        items.state.setName("パン")
        val unfinished = items.finish(entry)
        val asks = items.state.presented.overlay.isShowing(EntryItemModel.Overlay.discard)
        items.state.press(AmountCalculator.Key.Digit(9))
        val ready = items.finish(entry)

        assertTrue(blank)
        assertFalse(unfinished)
        assertTrue(asks)
        assertTrue(ready)
        assertEquals(listOf("パン"), entry.state.fields.form.items.map { it.name })
    }

    @Test
    fun keepsDraftWhenSlipCloses() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.addItem(item("牛乳", amount = 200))
        items.edit(index = 0, entry = entry)
        items.state.setName("豆乳")

        items.state.close()

        assertFalse(items.state.presented.isSlipOpen)
        assertNull(items.state.fields.draft.editing)
        assertEquals("豆乳", items.state.fields.draft.name)
    }

    @Test
    fun startsFreshEachTimeItemsOpen() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        entry.state.openItems()
        val first = entry.state.submodels.items
        first.startAdding(entry)
        first.state.setName("パン")
        entry.state.presented.overlay.closeAll()

        entry.state.openItems()

        val second = entry.state.submodels.items
        assertEquals(EntryModel.Overlay.Items, entry.state.presented.overlay.current)
        assertNotSame(first, second)
        assertFalse(second.state.presented.isSlipOpen)
        assertTrue(second.state.fields.draft.name.isEmpty())
    }
}
