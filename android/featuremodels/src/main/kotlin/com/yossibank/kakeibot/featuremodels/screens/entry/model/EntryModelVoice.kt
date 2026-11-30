package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.voice.VoiceReading
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier

const val recentMemoLimit = 6

data class VoiceUndo(
    val form: EntryForm,
    val calculator: AmountCalculator,
)

data class VoiceFilled(
    val walletId: Identifier<Wallet>?,
    val date: LocalDate?,
    val memo: String?,
)

fun EntryModel.apply(reading: VoiceReading): VoiceUndo {
    val calculator = state.submodels.calculator

    val undo = VoiceUndo(
        form = state.fields.form,
        calculator = calculator,
    )

    val amount = reading.amount
    val isAmountValid = amount != null && amount in 1..AmountCalculator.maxValue

    reading.walletId?.let { setWallet(it) }

    val categoryId = reading.categoryId?.takeIf { id -> output.categories.any { it.id == id } }
    var next = state.fields.form

    categoryId?.let { next = next.withCategory(it) }
    reading.date?.let { next = next.withDate(it) }
    reading.memo?.let { next = next.withStore(it) }

    state.fill(
        form = next,
        calculator = if (amount != null &&
            isAmountValid
        ) {
            AmountCalculator(amount = amount)
        } else {
            calculator
        },
        voiceFilled = VoiceFilled(
            walletId = reading.walletId,
            date = reading.date,
            memo = reading.memo,
        ),
    )

    if (isAmountValid) {
        state.focus(EntryModel.Field.amount)
    }

    return undo
}

val EntryModelOutput.isWalletFromVoice: Boolean
    get() = state.filled.voice?.walletId?.let { it == state.fields.form.walletId } ?: false

val EntryModelOutput.isDateFromVoice: Boolean
    get() = state.filled.voice?.date?.let { it == state.fields.form.date } ?: false

val EntryModelOutput.isMemoFromVoice: Boolean
    get() = state.filled.voice?.memo?.let { it.isNotEmpty() && it == state.store } ?: false

val EntryModelOutput.showsVoice: Boolean
    get() = state.fields.form.type != Entry.Kind.transfer

val EntryModelOutput.voiceHints: List<String>
    get() {
        val tags = allTags.filter { it.archivedAt == null }.map { it.name }
        val memos = input.recentMemos.mapNotNull { it.lines().firstOrNull() }

        return (
            categories.map { it.name } + tags + wallets.map { it.name } +
                templates.map { it.name } +
                memos
        )
            .map { it.trim() }
            .filter { it.isNotEmpty() }
            .distinct()
    }

fun EntryModelOutput.voiceReading(
    text: String,
    today: LocalDate,
): VoiceReading = VoiceReading.of(
    text = text,
    today = today,
    categories = categories,
    wallets = wallets,
)
