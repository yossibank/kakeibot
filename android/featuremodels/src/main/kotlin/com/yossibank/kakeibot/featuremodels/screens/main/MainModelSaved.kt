package com.yossibank.kakeibot.featuremodels.screens.main

import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.shared.Identifier

fun MainModel.saved(): List<String> {
    val tabs = listOf(
        state.tabs.current.name,
        state.tabs.visited.joinToString(tabSeparator) { it.name },
    )

    return tabs + saved(state.presented.sheet.current)
}

fun MainModel.Companion.restore(saved: List<String>): MainModel = MainModel(
    tab = MainModel.Tab.valueOf(saved[0]),
    visitedTabs = saved[1].split(tabSeparator).map(MainModel.Tab::valueOf).toSet(),
    sheet = sheet(saved.drop(2)),
)

private fun saved(sheet: MainModel.Sheet?): List<String> = when (sheet) {
    is MainModel.Sheet.Entry -> listOf(
        entrySheet,
        sheet.editing?.toString().orEmpty(),
        sheet.date?.toString().orEmpty(),
    )

    MainModel.Sheet.Budget -> listOf(budgetSheet)

    is MainModel.Sheet.Settings -> listOf(settingsSheet)

    null -> emptyList()
}

private fun sheet(names: List<String>): MainModel.Sheet? = when (names.firstOrNull()) {
    entrySheet -> MainModel.Sheet.Entry(
        editing = names.getOrNull(1)?.let { Identifier.parse(it) },
        date = names.getOrNull(2)?.let { LocalDate.parse(it) },
    )

    budgetSheet -> MainModel.Sheet.Budget

    settingsSheet -> MainModel.Sheet.Settings()

    else -> null
}

private const val entrySheet = "entry"
private const val budgetSheet = "budget"
private const val settingsSheet = "settings"
private const val tabSeparator = ","
