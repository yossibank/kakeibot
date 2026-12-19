package com.yossibank.kakeibot.featuremodels.screens.entry.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.category.EntryCategory
import com.yossibank.kakeibot.core.concepts.category.EntryTag
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.screens.entry.sheet.EntryItemModel
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenEditable
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenOutcome
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait
import com.yossibank.kakeibot.featuremodels.shared.model.Shown
import com.yossibank.kakeibot.store.queries.methods.entry

class EntryModelState(
    date: LocalDate,
    internal val wait: ScreenWait,
) {
    val notices = Notices(wait)
    val task = ModelTask(notices.error)
    val outcome = ScreenOutcome<EntryModel.Outcome>()
    val presented = Presented()

    var fields: Fields by mutableStateOf(Fields(form = EntryForm(date = date)))
        private set

    var focus: FieldFocus by mutableStateOf(FieldFocus())
        private set

    var filled: Filled by mutableStateOf(Filled())
        private set

    val submodels = Submodels(this, wait)

    data class Filled(
        val voice: VoiceFilled? = null,
    )

    data class Fields(
        val form: EntryForm,
    ) : ScreenEditable

    class Presented : ScreenEditable {
        val overlay = Shown<EntryModel.Overlay>()
    }

    class Notices(
        wait: ScreenWait,
    ) {
        val error = ErrorNotice(wait)
    }

    class Submodels(
        entry: EntryModelState,
        wait: ScreenWait,
    ) {
        var calculator: AmountCalculator by mutableStateOf(AmountCalculator())
            internal set

        var feeCalculator: AmountCalculator by mutableStateOf(AmountCalculator())
            internal set

        var items: EntryItemModel by mutableStateOf(EntryItemModel(entry, wait))
            internal set
    }

    fun update(change: EntryForm.() -> EntryForm) {
        fields = fields.copy(form = fields.form.change())
    }

    fun focus(field: EntryModel.Field) {
        focus = focus.moved(to = field, type = fields.form.type)
    }

    fun select(date: LocalDate) {
        update { withDate(date) }
        focus(EntryModel.Field.amount)
    }

    fun openItems() {
        submodels.items = EntryItemModel(this, wait)
        presented.overlay.show(EntryModel.Overlay.Items)
    }

    fun press(key: AmountCalculator.Key) {
        if (focus.field == EntryModel.Field.fee) {
            submodels.feeCalculator = submodels.feeCalculator.press(key)
        } else {
            submodels.calculator = submodels.calculator.press(key)
        }
    }

    fun setAmount(amount: Int) {
        submodels.calculator = AmountCalculator(amount = amount)
    }

    fun setFee(amount: Int) {
        submodels.feeCalculator = AmountCalculator(amount = amount)
    }

    fun clear() {
        update { cleared() }
        submodels.calculator = AmountCalculator()
        submodels.feeCalculator = AmountCalculator()
        filled = Filled()
    }

    fun select(category: EntryCategory) {
        update { withCategory(category.id) }
        focus(EntryModel.Field.amount)
    }

    fun toggleTag(id: Identifier<EntryTag>) {
        update { copy(tagId = if (tagId == id) null else id) }
    }

    fun applyRoute(route: TransferRoute) {
        update { withWallet(route.walletId).copy(toWalletId = route.toWalletId) }
    }

    fun selectDestination(wallet: Wallet) {
        update { copy(toWalletId = wallet.id) }
        focus(EntryModel.Field.transfer)
    }

    fun swapWallets() {
        update {
            copy(
                walletId = toWalletId,
                toWalletId = walletId,
                billMonth = null,
            )
        }
    }

    val store: String
        get() = fields.form.store

    fun setStore(store: String) {
        update { withStore(store) }
    }

    fun undo(undo: VoiceUndo) {
        val restored = fields.form.copy(
            date = undo.form.date,
            categoryId = undo.form.categoryId,
            tagId = undo.form.tagId,
            walletId = undo.form.walletId,
            memo = undo.form.memo,
            billMonth = undo.form.billMonth,
        )

        fill(
            form = restored,
            calculator = undo.calculator,
            voiceFilled = null,
        )
    }

    internal fun fill(
        form: EntryForm,
        calculator: AmountCalculator,
        voiceFilled: VoiceFilled?,
    ) {
        fields = fields.copy(form = form)
        submodels.calculator = calculator
        filled = Filled(voice = voiceFilled)
    }

    internal fun load(
        form: EntryForm,
        amount: Int,
        fee: Int,
    ) {
        fields = fields.copy(form = form)
        submodels.calculator = AmountCalculator(amount = amount)
        submodels.feeCalculator = AmountCalculator(amount = fee)
    }

    internal fun startAgain(today: LocalDate) {
        update {
            copy(
                date = today,
                billMonth = null,
                items = emptyList(),
                taxIncluded = false,
                templateId = null,
            )
        }

        submodels.feeCalculator = AmountCalculator()
        filled = Filled()
        focus(EntryModel.Field.amount)
    }
}
