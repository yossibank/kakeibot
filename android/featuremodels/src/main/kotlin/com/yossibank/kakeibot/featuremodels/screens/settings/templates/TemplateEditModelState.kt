package com.yossibank.kakeibot.featuremodels.screens.settings.templates

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.category.EntryCategory
import com.yossibank.kakeibot.core.concepts.category.EntryTag
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.EntryTemplateDraft
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenEditable
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait

class TemplateEditModelState(
    draft: EntryTemplateDraft,
    wait: ScreenWait,
) {
    val notices = Notices(wait)
    val task = ModelTask(notices.error)
    val submodels = Submodels(amount = draft.amount ?: 0)

    var fields: Fields by mutableStateOf(Fields(form = draft))
        private set

    data class Fields(
        val form: EntryTemplateDraft,
    ) : ScreenEditable

    class Notices(
        wait: ScreenWait,
    ) {
        val error = ErrorNotice(wait)
    }

    class Submodels(
        amount: Int,
    ) {
        var calculator: AmountCalculator by mutableStateOf(AmountCalculator(amount = amount))
            internal set
    }

    fun update(change: EntryTemplateDraft.() -> EntryTemplateDraft) {
        fields = fields.copy(form = fields.form.change())
    }

    fun select(category: EntryCategory?) {
        update { withCategory(category?.id) }
    }

    fun select(wallet: Wallet) {
        update { withWallet(wallet.id) }
    }

    fun toggleTag(id: Identifier<EntryTag>) {
        update { copy(tagId = if (tagId == id) null else id) }
    }

    fun press(key: AmountCalculator.Key) {
        submodels.calculator = submodels.calculator.press(key)
    }

    internal fun restore(saved: TemplateEditModelSaved) {
        fields = Fields(form = saved.form.draft)
        submodels.calculator = AmountCalculator(amount = saved.amount)
    }
}

private fun EntryTemplateDraft.withCategory(id: Identifier<EntryCategory>?): EntryTemplateDraft {
    if (id == categoryId) {
        return this
    }

    return copy(
        categoryId = id,
        tagId = null,
    )
}

private fun EntryTemplateDraft.withWallet(id: Identifier<Wallet>?): EntryTemplateDraft {
    if (id == walletId) {
        return this
    }

    return copy(
        walletId = id,
        billShift = 0,
    )
}
