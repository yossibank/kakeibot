package com.yossibank.kakeibot.featuremodels.screens.tabs.review.model

import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.category.EntryCategory
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.review.ReviewKind
import com.yossibank.kakeibot.core.concepts.review.ReviewPeriod
import com.yossibank.kakeibot.core.concepts.review.ReviewSummary
import com.yossibank.kakeibot.featuremodels.screens.tabs.review.parts.ReviewText
import com.yossibank.kakeibot.featuremodels.screens.tabs.review.parts.entryType
import com.yossibank.kakeibot.featuremodels.shared.amount.AmountText
import com.yossibank.kakeibot.featuremodels.shared.amount.clamped
import com.yossibank.kakeibot.featuremodels.shared.period.PeriodText
import com.yossibank.kakeibot.store.records.settingkeys.monthStartDay
import com.yossibank.kakeibot.store.records.settingkeys.weekStart
import kotlin.math.abs

class ReviewModelOutput(
    private val input: ReviewModelInput,
    private val state: ReviewModelState,
) {
    val period: ReviewPeriod
        get() = ReviewPeriod(
            scale = input.scale,
            containing = input.today,
            monthStartDay = input.monthStartDay,
            weekStart = input.weekStart,
        ).adding(count = state.cursor.offset)

    val canMoveForward: Boolean
        get() = state.cursor.canMoveForward

    val title: String
        get() {
            val range = period.range

            return when (input.scale) {
                ReviewPeriod.Scale.week -> {
                    PeriodText.range(
                        period = range,
                        today = input.today,
                    )
                }

                ReviewPeriod.Scale.month -> {
                    val month = range.start.periodMonth(startingOn = input.monthStartDay)

                    "${month.year}年 ${month.month}月"
                }

                ReviewPeriod.Scale.year -> {
                    "${range.endInclusive.year}年"
                }
            }
        }

    val rangeText: String
        get() = PeriodText.range(period.range)

    val summary: ReviewSummary by derivedStateOf {
        ReviewSummary(
            entries = input.list.value?.entries ?: emptyList(),
            range = period.range,
        )
    }

    val previousTotal: Long
        get() {
            val previous = ReviewSummary(
                entries = input.list.value?.entries ?: emptyList(),
                range = period.comparisonRange(today = input.today),
            )

            return total(of = previous)
        }

    val hasPreviousEntries: Boolean
        get() {
            val range = period.comparisonRange(today = input.today)
            return input.list.value?.entries.orEmpty().any { it.date in range }
        }

    val comparisonText: String
        get() {
            if (!hasPreviousEntries) {
                return "比べる記録がまだありません"
            }

            val previous = ReviewText.previousName(
                scale = input.scale,
                isPartial = input.today in period.range,
            )

            val amount = AmountText.text(abs(change).clamped)

            return when {
                change > 0 -> "${previous}より $amount 多い"
                change < 0 -> "${previous}より $amount 少ない"
                else -> "${previous}と同じ"
            }
        }

    val change: Long
        get() = total - previousTotal

    val total: Long
        get() = total(of = summary)

    val rows: List<ReviewModel.Row>
        get() {
            val list = input.list.value ?: return emptyList()
            val type = input.kind.entryType ?: return emptyList()
            val breakdown = summary.breakdown(of = type) ?: return emptyList()

            if (breakdown.total <= 0) {
                return emptyList()
            }

            val shares = breakdown.byCategory
                .mapNotNull { (id, amount) -> list.categories[id]?.let { it to amount } }
                .sortedWith(
                    compareByDescending<Pair<EntryCategory, Long>> { it.second }
                        .thenBy { it.first.sortOrder },
                )

            val percents = ReviewText.shares(shares.map { it.second })

            return shares.zip(percents) { (category, amount), percent ->
                val icon = list.icons[category.iconId]

                ReviewModel.Row(
                    key = category.id.toString(),
                    icon = icon,
                    name = category.name,
                    color = icon?.color,
                    amount = amount,
                    ratio = amount.toDouble() / breakdown.total.toDouble(),
                    percent = percent,
                )
            }
        }

    val balanceBars: List<ReviewModel.BalanceBar>
        get() {
            if (input.kind != ReviewKind.balance) {
                return emptyList()
            }

            val income = summary.income.total
            val expense = summary.expense.total
            val largest = maxOf(income, expense)

            return listOf(
                Triple("収入", Entry.Kind.income, income),
                Triple("支出", Entry.Kind.expense, expense),
            ).map { (title, type, amount) ->
                ReviewModel.BalanceBar(
                    title = title,
                    type = type,
                    amount = amount,
                    ratio = if (largest > 0) amount.toDouble() / largest.toDouble() else 0.0,
                )
            }
        }

    private fun total(of: ReviewSummary): Long = when (input.kind) {
        ReviewKind.expense -> of.expense.total
        ReviewKind.income -> of.income.total
        ReviewKind.balance -> of.balance
    }
}
