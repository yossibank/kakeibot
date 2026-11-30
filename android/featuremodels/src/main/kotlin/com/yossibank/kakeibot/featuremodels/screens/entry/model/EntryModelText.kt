package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.featuremodels.shared.amount.AmountText
import com.yossibank.kakeibot.featuremodels.shared.amount.symbol
import com.yossibank.kakeibot.featuremodels.shared.entrylist.EntryText

val EntryModelOutput.walletTitle: String
    get() = EntryText.walletTitle(state.fields.form.type)

val EntryModelOutput.dateValue: String
    get() = EntryText.dateValue(
        date = state.fields.form.date,
        today = input.today,
    )

val EntryModelOutput.canSave: Boolean
    get() = draft?.problems?.isEmpty() == true

val EntryModelOutput.opensKeypadOnSave: Boolean
    get() = state.focus.field != EntryModel.Field.amount && isBlank

val EntryModelOutput.saveTitle: String
    get() {
        if (isEditing) {
            return saveAction
        }

        if (amount <= 0) {
            return "金額を入れてください"
        }

        if (state.fields.form.type == Entry.Kind.transfer &&
            state.fields.form.toWalletId == null
        ) {
            return "${EntryText.destinationTitle}を選んでください"
        }

        return saveAction
    }

val EntryModelOutput.expressionText: String?
    get() {
        val calculator = activeCalculator
        val note = calculator.taxNote

        if (note != null) {
            return "${AmountText.number(note.base)} の税込み ${note.rate.rawValue}%"
        }

        if (!calculator.hasOperation) {
            return null
        }

        return calculator.tokens.joinToString(" ") { token ->
            when (token) {
                is AmountCalculator.Token.Number -> AmountText.number(token.number)
                is AmountCalculator.Token.Operation -> token.operation.symbol
            }
        }
    }

val EntryModelOutput.routeText: String
    get() {
        val source = wallet?.name
        val destination = toWallet?.name

        if (source == null || destination == null) {
            return "口座を選ぶ"
        }

        return "$source → $destination"
    }

val EntryModelOutput.categoryText: String
    get() {
        val name = category?.name ?: return "選ぶ"
        val tag = tags.firstOrNull { it.id == state.fields.form.tagId }?.name ?: return name
        return "$name・$tag"
    }

private val EntryModelOutput.saveAction: String
    get() = when {
        isEditing -> "変更を保存"
        state.fields.form.type == Entry.Kind.transfer -> "振り替える"
        else -> "記録する"
    }
