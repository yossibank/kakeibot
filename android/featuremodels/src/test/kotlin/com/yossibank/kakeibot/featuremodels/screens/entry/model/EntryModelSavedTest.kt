package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.featuremodels.support.modelTest
import org.junit.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class EntryModelSavedTest {
    @Test
    fun keepsTypedValuesWhenRestored() = modelTest(today = "2026-10-12") { setup ->
        val model = setup.loadedModel()
        val wallet = setup.options().wallets.last()
        val bread = item(name = "パン", amount = 300, taxRate = AmountCalculator.TaxRate.reduced)

        model.state.update {
            copy(
                memo = "ランチ",
                walletId = wallet.id,
                items = listOf(bread),
            )
        }

        model.state.select(setup.today.adding(days = -1))
        model.press(1, 2, 0, 0)

        val restored = EntryModel(
            parts = setup.parts,
            today = setup.today,
            saved = model.saved(),
        )

        restored.load()

        assertEquals(model.state.fields, restored.state.fields)
        assertEquals(1200, restored.output.amount)
        assertTrue(restored.output.isChanged)
    }

    @Test
    fun keepsTypedValuesOverEditedEntryWhenRestored() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.save(Entry.Kind.expense, amount = 980, on = setup.today, memo = "ランチ")
        val model = setup.loadedModel(editing = entry.id)

        model.state.update { copy(memo = "夕食") }
        model.state.setAmount(1500)

        val restored = EntryModel(
            parts = setup.parts,
            today = setup.today,
            editing = entry.id,
            saved = model.saved(),
        )

        restored.load()

        assertEquals("夕食", restored.state.fields.form.memo)
        assertEquals(1500, restored.output.amount)
        assertTrue(restored.output.isChanged)
    }
}
