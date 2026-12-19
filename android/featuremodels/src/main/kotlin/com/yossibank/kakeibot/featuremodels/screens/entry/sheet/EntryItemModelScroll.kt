package com.yossibank.kakeibot.featuremodels.screens.entry.sheet

import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModel

fun EntryItemModel.scroll(
    index: Int,
    entry: EntryModel,
) {
    if (index !in entry.state.fields.form.items.indices) {
        return
    }

    state.outcome.send(EntryItemModel.ScrollTarget.Row(index))
}

fun EntryItemModel.scrollToLive() {
    if (state.presented.isSlipOpen) {
        state.outcome.send(EntryItemModel.ScrollTarget.Live)
    }
}
