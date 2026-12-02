package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

enum class RecurringPanel(
    val title: String,
) {
    amount("金額"),
    start("始まり"),
    end("終わり"),
    holiday("休日なら"),
    closing("金額の決め方"),
    fee("手数料"),
    count("回数"),
    remind("前に知らせる"),
}
