package com.yossibank.kakeibot.featuremodels.screens.entry.sheet

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModelInput
import com.yossibank.kakeibot.featuremodels.screens.entry.model.addItem
import com.yossibank.kakeibot.featuremodels.screens.entry.model.item
import com.yossibank.kakeibot.featuremodels.screens.entry.model.loadedModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.newItemModel
import com.yossibank.kakeibot.featuremodels.support.modelTest
import org.junit.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class EntryItemModelTaxRateTest {
    @Test
    fun fillsSavedTaxRateOfChosenName() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.input.itemHistory =
            EntryModelInput.ItemHistory(
                taxRates = mapOf("ヨーグルト" to AmountCalculator.TaxRate.reduced),
            )
        entry.addItem(item("洗剤", amount = 398, taxRate = AmountCalculator.TaxRate.standard))

        items.startAdding(entry)
        val started = items.state.fields.draft.taxRate
        items.choose("ヨーグルト", entry)

        assertEquals(AmountCalculator.TaxRate.standard, started)
        assertEquals(AmountCalculator.TaxRate.reduced, items.state.fields.draft.taxRate)
    }

    @Test
    fun fillsSavedTaxRateOfTypedName() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.input.itemHistory = EntryModelInput.ItemHistory(taxRates = mapOf("弁当" to null))
        entry.addItem(item("洗剤", amount = 398, taxRate = AmountCalculator.TaxRate.standard))

        items.startAdding(entry)
        items.state.setName(" 弁当 ")
        items.showAmount(entry)

        assertNull(items.state.fields.draft.taxRate)
    }

    @Test
    fun keepsLastRowTaxRateForUnknownName() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.input.itemHistory =
            EntryModelInput.ItemHistory(
                taxRates = mapOf("ヨーグルト" to AmountCalculator.TaxRate.reduced),
            )
        entry.addItem(item("洗剤", amount = 398, taxRate = AmountCalculator.TaxRate.standard))

        items.startAdding(entry)
        items.choose("ヨーグルト", entry)
        items.showName()
        items.state.setName("スポンジ")
        items.showAmount(entry)

        assertEquals(AmountCalculator.TaxRate.standard, items.state.fields.draft.taxRate)
    }

    @Test
    fun prefersTaxRateOfSameNameOnReceipt() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.input.itemHistory =
            EntryModelInput.ItemHistory(
                taxRates = mapOf("ヨーグルト" to AmountCalculator.TaxRate.reduced),
            )
        entry.addItem(item("ヨーグルト", amount = 138, taxRate = AmountCalculator.TaxRate.standard))
        entry.addItem(item("弁当", amount = 540))

        items.startAdding(entry)
        items.choose("ヨーグルト", entry)

        assertEquals(AmountCalculator.TaxRate.standard, items.state.fields.draft.taxRate)
    }

    @Test
    fun keepsTaxRateChosenByHand() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.input.itemHistory =
            EntryModelInput.ItemHistory(
                taxRates = mapOf("ヨーグルト" to AmountCalculator.TaxRate.reduced),
            )

        items.startAdding(entry)
        items.choose("ヨーグルト", entry)
        items.state.select(AmountCalculator.TaxRate.standard)
        items.showName()
        items.showAmount(entry)

        assertEquals(AmountCalculator.TaxRate.standard, items.state.fields.draft.taxRate)
    }

    @Test
    fun keepsTaxRateOfEditedRowAndDiscount() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        val items = entry.newItemModel()
        entry.input.itemHistory = EntryModelInput.ItemHistory(
            taxRates = mapOf(
                "ヨーグルト" to AmountCalculator.TaxRate.reduced,
                "シール値引" to AmountCalculator.TaxRate.reduced,
            ),
        )
        entry.addItem(item("牛乳", amount = 198, taxRate = AmountCalculator.TaxRate.standard))

        items.edit(index = 0, entry = entry)
        items.state.setName("ヨーグルト")
        items.showName()
        items.showAmount(entry)
        val edited = items.state.fields.draft.taxRate
        items.startAdding(entry)
        items.state.setName("シール値引")
        items.state.toggleDiscount()
        items.showAmount(entry)

        assertEquals(AmountCalculator.TaxRate.standard, edited)
        assertEquals(AmountCalculator.TaxRate.standard, items.state.fields.draft.taxRate)
    }
}
