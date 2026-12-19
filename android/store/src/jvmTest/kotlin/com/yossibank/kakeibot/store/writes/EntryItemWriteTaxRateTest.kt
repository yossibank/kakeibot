package com.yossibank.kakeibot.store.writes

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.EntryItem
import com.yossibank.kakeibot.store.writes.methods.itemTaxRates
import com.yossibank.kakeibot.store.writes.methods.saveEntry
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals

class EntryItemWriteTaxRateTest {
    @Test
    fun readsLatestTaxRateOfEachItemName() = runTest {
        val setup = EntryWriteTest.Setup.make()

        val batches = listOf(
            listOf(
                EntryItem.Draft(
                    name = "牛乳",
                    amount = 198,
                    taxRate = AmountCalculator.TaxRate.standard,
                ),
                EntryItem.Draft(
                    name = "弁当",
                    amount = 540,
                    taxRate = AmountCalculator.TaxRate.reduced,
                ),
            ),
            listOf(
                EntryItem.Draft(
                    name = "牛乳",
                    amount = 198,
                    taxRate = AmountCalculator.TaxRate.reduced,
                ),
                EntryItem.Draft(
                    name = "弁当",
                    amount = 540,
                ),
                EntryItem.Draft(
                    name = "値引",
                    amount = -30,
                    taxRate = AmountCalculator.TaxRate.reduced,
                ),
            ),
        )

        for ((offset, items) in batches.withIndex()) {
            setup.database.saveEntry(
                setup.draft.copy(items = items),
                at = setup.now.plusSeconds(offset * 60L),
            )
        }

        val rates = setup.database.itemTaxRates(limit = 10)

        assertEquals(mapOf("牛乳" to AmountCalculator.TaxRate.reduced, "弁当" to null), rates)

        setup.database.close()
    }
}
