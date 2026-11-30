package com.yossibank.kakeibot.featuremodels.screens.settings.templates

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplateDraft
import com.yossibank.kakeibot.featuremodels.support.modelTest
import org.junit.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class TemplateEditModelSavedTest {
    @Test
    fun keepsTypedValuesWhenRestored() = modelTest(today = "2026-10-17") { setup ->
        val draft = EntryTemplateDraft(
            name = "",
            type = Entry.Kind.expense,
            amount = null,
            categoryId = null,
            walletId = null,
        )

        val model = TemplateEditModel(parts = setup.parts, draft = draft)
        val wallet = setup.options().wallets.last()

        model.load()
        model.state.update { copy(name = "ランチ", memo = "社食", walletId = wallet.id) }
        model.state.press(AmountCalculator.Key.Digit(5))
        model.state.press(AmountCalculator.Key.DoubleZero)

        val restored = TemplateEditModel(
            parts = setup.parts,
            draft = draft,
            saved = model.saved(),
        )

        restored.load()

        assertEquals(model.state.fields, restored.state.fields)
        assertEquals(500, restored.output.amount)
        assertTrue(restored.flow.output.isChanged)
    }
}
