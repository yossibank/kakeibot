package com.yossibank.kakeibot.featuremodels.screens.settings.budgets

import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.budget.BudgetUsage
import com.yossibank.kakeibot.core.concepts.budget.amount
import com.yossibank.kakeibot.core.concepts.category.EntryCategory
import com.yossibank.kakeibot.core.concepts.date.YearMonth
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.entry.within
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.amount.AmountText
import com.yossibank.kakeibot.featuremodels.shared.amount.clamped
import com.yossibank.kakeibot.featuremodels.shared.period.PeriodText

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

    val suggestions: List<BudgetListModel.Suggestion>
        get() {
            val target = state.presented.editing ?: return emptyList()
            val month = month ?: return emptyList()
            val categoryId = target.categoryId
            val recurring = if (categoryId == null) recurringExpense else 0L
            val seen = mutableSetOf<Int>()

            return listOf(
                BudgetListModel.Suggestion(
                    title = "先月",
                    amount = spent(categoryId, month.adding(months = -1)).clamped,
                ),
                BudgetListModel.Suggestion(
                    title = "3 か月の平均",
                    amount = averageSpent(categoryId).clamped,
                ),
                BudgetListModel.Suggestion(
                    title = "固定費",
                    amount = recurring.clamped,
                ),
            ).filter { it.amount > 0 && seen.add(it.amount) }
        }

    fun usage(categoryId: Identifier<EntryCategory>?): BudgetUsage? {
        val overview = input.overview ?: return null
        val budget = amount(categoryId) ?: return null

        return BudgetUsage(
            budget = budget,
            carryover = if (categoryId == null) carryover else 0L,
            spent = spent(categoryId),
            today = overview.today,
            periodEnd = overview.period.endInclusive,
        )
    }

    val periodText: String
        get() = input.overview?.period?.let(PeriodText::range) ?: ""

    val startText: String
        get() = "${month?.month ?: ""}月（$periodText）から使う額"

    val categoriesNote: String
        get() = "合計 ${AmountText.text(amount = categoriesTotal)}"

    val unbudgetedNote: String
        get() = "${unbudgeted.size} カテゴリ"

    val recurringText: String
        get() {
            val amount = AmountText.text(amount = recurringExpense.clamped)
            return "この月の固定費は $amount。予算の目安にできます"
        }

    internal fun spentByCategory(month: YearMonth): Map<Identifier<EntryCategory>?, Long> {
        val overview = input.overview ?: return emptyMap()
        val period = month.period(startingOn = overview.monthStartDay)

        val expenses = overview.list?.days
            ?.within(period)
            .orEmpty()
            .flatMap { it.entries }
            .filter { it.type == Entry.Kind.expense }

        val byCategory = expenses
            .filter { it.categoryId != null }
            .groupBy { it.categoryId }
            .mapValues { (_, entries) -> entries.sumOf { it.amount.toLong() } }

        return byCategory + (null to expenses.sumOf { it.amount.toLong() })
    }

    private val monthSpent: Map<Identifier<EntryCategory>?, Long> by derivedStateOf {
        month?.let { spentByCategory(it) }.orEmpty()
    }

    private fun spent(
        categoryId: Identifier<EntryCategory>?,
        month: YearMonth,
    ): Long = spentByCategory(month)[categoryId] ?: 0L

    private fun averageSpent(categoryId: Identifier<EntryCategory>?): Long {
        val overview = input.overview ?: return 0L
        val month = month ?: return 0L
        val firstDate = overview.list?.days?.minOfOrNull { it.date } ?: return 0L

        val months = (1..averageMonths)
            .map { month.adding(months = -it) }
            .filter { it.period(startingOn = overview.monthStartDay).endInclusive >= firstDate }

        if (months.size < 2) {
            return 0L
        }

        val total = months.sumOf { month ->
            spent(
                categoryId = categoryId,
                month = month,
            )
        }

        val unit = months.size.toLong() * averageUnit

        return (total + unit - 1) / unit * averageUnit
    }
}

private const val averageMonths = 3
private const val averageUnit = 100
