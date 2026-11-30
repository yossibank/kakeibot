package com.yossibank.kakeibot.featuremodels.screens.settings.budgets

import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.budget.amount
import com.yossibank.kakeibot.core.concepts.category.EntryCategory
import com.yossibank.kakeibot.core.concepts.date.YearMonth
import com.yossibank.kakeibot.core.shared.Identifier

class BudgetListModelOutput(
    internal val input: BudgetListModelInput,
    internal val state: BudgetListModelState,
) {
    val month: YearMonth?
        get() = input.overview?.month

    val recurringExpense: Long
        get() = input.overview?.recurringExpense ?: 0L

    val categories: List<EntryCategory> by derivedStateOf {
        input.categoryList?.categories.orEmpty().filter { category ->
            category.kind == EntryCategory.Kind.expense && category.archivedAt == null
        }
    }

    val budgeted: List<EntryCategory> by derivedStateOf {
        categories.filter { amount(it.id) != null }
    }

    val unbudgeted: List<EntryCategory> by derivedStateOf {
        categories
            .filter { amount(it.id) == null }
            .withIndex()
            .sortedWith(
                compareByDescending<IndexedValue<EntryCategory>> { spent(it.value.id) }
                    .thenBy { it.index },
            ).map { it.value }
    }

    val totalAmount: Int?
        get() = amount(null)

    val isCarryoverOn: Boolean
        get() = input.overview?.carryoverFrom != null

    val carryover: Long
        get() = input.overview?.budgetCarryover ?: 0L

    val categoriesTotal: Int
        get() = categories.sumOf { amount(it.id) ?: 0 }

    val editingAmount: Int?
        get() = state.presented.editing?.let { amount(it.categoryId) }

    val canSave: Boolean
        get() = state.submodels.calculator.amount > 0

    val isChanged: Boolean
        get() = state.presented.editing != null &&
            state.submodels.calculator.amount != (editingAmount ?: 0)

    fun amount(categoryId: Identifier<EntryCategory>?): Int? {
        val month = month ?: return null

        return input.overview?.budgets?.amount(
            categoryId = categoryId,
            month = month,
        )
    }

    fun spent(categoryId: Identifier<EntryCategory>?): Long = monthSpent[categoryId] ?: 0L

    fun icon(category: EntryCategory) = input.categoryList?.icons?.get(category.iconId)

    private val monthSpent: Map<Identifier<EntryCategory>?, Long> by derivedStateOf {
        month?.let { spentByCategory(it) }.orEmpty()
    }
}
