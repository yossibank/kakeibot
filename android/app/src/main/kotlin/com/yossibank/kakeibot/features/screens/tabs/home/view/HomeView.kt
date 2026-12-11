package com.yossibank.kakeibot.features.screens.tabs.home.view

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.core.concepts.budget.BudgetUsage
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.designsystem.components.budget.budgetText
import com.yossibank.kakeibot.designsystem.components.dial.HalfDial
import com.yossibank.kakeibot.designsystem.components.notice.noticeBanner
import com.yossibank.kakeibot.designsystem.components.surface.Hairline
import com.yossibank.kakeibot.designsystem.components.surface.VerticalRule
import com.yossibank.kakeibot.designsystem.components.surface.card
import com.yossibank.kakeibot.designsystem.components.text.AmountText
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.FontTextStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.displayFont
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.screens.tabs.home.model.HomeModel
import com.yossibank.kakeibot.featuremodels.screens.tabs.home.model.HomeRecentDay
import com.yossibank.kakeibot.featuremodels.shared.amount.clamped
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.features.shared.entrylist.EntryItemRow
import com.yossibank.kakeibot.features.shared.placeholder.EmptyPlaceholder
import com.yossibank.kakeibot.features.shared.placeholder.LoadFailedPlaceholder
import com.yossibank.kakeibot.features.shared.settingsparts.input.RoundIconButton
import com.yossibank.kakeibot.features.shared.tab.TabScreen
import com.yossibank.kakeibot.features.shared.tab.rememberTabModel
import kotlin.math.abs

@Composable
fun HomeView(
    parts: ScreenParts,
    today: LocalDate,
    onOpenBudget: () -> Unit,
    onOpenEntry: (Identifier<Entry>) -> Unit,
    onAddEntry: () -> Unit,
    onOpenSettings: () -> Unit,
) {
    val model = rememberTabModel(parts, today) { round ->
        HomeModel(
            parts = parts,
            today = today,
            round = round,
        )
    }

    TabScreen(model = model) {
        item(key = "title") {
            TitleRow(
                model = model,
                onOpenSettings = onOpenSettings,
            )
        }

        noticeBanner(notice = model.state.notices.error)

        item(key = "budget") {
            BudgetCard(
                model = model,
                onOpenBudget = onOpenBudget,
            )
        }

        item(key = "recent") {
            RecentCard(
                model = model,
                onOpenEntry = onOpenEntry,
                onAddEntry = onAddEntry,
            )
        }
    }
}

@Composable
private fun TitleRow(
    model: HomeModel,
    onOpenSettings: () -> Unit,
) {
    Row(
        horizontalArrangement = Arrangement.spacedBy(Spacing.m),
        verticalAlignment = Alignment.Bottom,
    ) {
        Text(
            text = model.output.month?.let { "${it.month}月" } ?: "",
            modifier = Modifier.alignByBaseline(),
            color = Palette.accentStrong,
            style = displayFont(size = FontSize.headline),
        )

        Text(
            text = model.output.periodText,
            modifier = Modifier
                .alignByBaseline()
                .weight(1f),
            color = Palette.subtext,
            style = textFont(style = FontTextStyle.caption),
        )

        RoundIconButton(
            icon = R.drawable.ic_settings,
            onSelect = onOpenSettings,
        )
    }
}

@Composable
private fun BudgetCard(
    model: HomeModel,
    onOpenBudget: () -> Unit,
) {
    val usage = model.output.usage

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .card()
            .padding(Spacing.l),
        verticalArrangement = Arrangement.spacedBy(Spacing.m),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Dial(
            usage = usage,
            monthExpense = model.output.monthExpense,
            isFailed = model.output.isFailed,
        )

        BudgetLink(
            usage = usage,
            onOpenBudget = onOpenBudget,
        )

        Hairline()

        DialStats(model = model)
    }
}

@Composable
private fun BudgetLink(
    usage: BudgetUsage?,
    onOpenBudget: () -> Unit,
) {
    Row(
        modifier = Modifier
            .clickable(onClick = onOpenBudget)
            .padding(
                horizontal = Spacing.m,
                vertical = Spacing.xs,
            ),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = usage?.budgetText ?: "予算を決めると、あといくら使えるかが出ます",
            color = if (usage == null) Palette.accent else Palette.subtext,
            style = textFont(style = FontTextStyle.subheadline),
        )

        Icon(
            painter = painterResource(R.drawable.ic_chevron_right),
            contentDescription = null,
            modifier = Modifier.size(18.dp),
            tint = if (usage == null) Palette.accent else Palette.subtext,
        )
    }
}

@Composable
private fun DialStats(model: HomeModel) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Stat(
            title = "今日の支出",
            amount = model.output.todayExpense,
            type = Entry.Kind.expense,
            isFailed = model.output.isFailed,
            modifier = Modifier.weight(1f),
        )

        VerticalRule()

        Stat(
            title = model.output.middleTitle,
            amount = model.output.middleAmount,
            type = Entry.Kind.expense,
            isFailed = model.output.isFailed,
            modifier = Modifier.weight(1f),
        )

        VerticalRule()

        Stat(
            title = "今月の収入",
            amount = model.output.monthIncome,
            type = Entry.Kind.income,
            isFailed = model.output.isFailed,
            modifier = Modifier.weight(1f),
        )
    }
}

@Composable
private fun Dial(
    usage: BudgetUsage?,
    monthExpense: Long,
    isFailed: Boolean,
) {
    val isOver = usage?.isOver ?: false
    val color = if (isOver) Palette.negative else Palette.accentStrong

    Box(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = Spacing.xxl),
        contentAlignment = Alignment.BottomCenter,
    ) {
        HalfDial(
            progress = if (isFailed) 0.0 else usage?.progress ?: 0.0,
            color = if (isOver) Palette.negative else Palette.accent,
        )

        Column(
            modifier = Modifier.padding(horizontal = Spacing.xxl),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Text(
                text = when {
                    usage == null -> "今月の支出"
                    isOver -> "予算オーバー"
                    else -> "今月あといくら"
                },
                color = Palette.accent,
                style = textFont(style = FontTextStyle.caption),
            )

            if (isFailed) {
                UnknownAmount(
                    style = displayFont(
                        size = FontSize.display,
                        weight = FontWeight.Bold,
                    ),
                )
            } else {
                AmountText(
                    amount = (usage?.let { abs(it.remaining) } ?: monthExpense).clamped,
                    style = displayFont(
                        size = FontSize.display,
                        weight = FontWeight.Bold,
                    ),
                    color = color,
                )
            }
        }
    }
}

@Composable
private fun Stat(
    title: String,
    amount: Long,
    type: Entry.Kind,
    isFailed: Boolean,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier,
        verticalArrangement = Arrangement.spacedBy(Spacing.xxs),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(
            text = title,
            color = Palette.subtext,
            style = textFont(style = FontTextStyle.caption),
        )

        if (isFailed) {
            UnknownAmount(style = displayFont(size = FontSize.body))
        } else {
            AmountText(
                amount = amount.clamped,
                style = displayFont(size = FontSize.body),
                type = type,
            )
        }
    }
}

@Composable
private fun UnknownAmount(style: TextStyle) {
    Text(
        text = "—",
        color = Palette.subtext,
        style = style,
    )
}

@Composable
private fun RecentCard(
    model: HomeModel,
    onOpenEntry: (Identifier<Entry>) -> Unit,
    onAddEntry: () -> Unit,
) {
    val days = model.output.recentDays

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .card()
            .padding(horizontal = Spacing.l)
            .padding(
                top = Spacing.m,
                bottom = Spacing.xs,
            ),
    ) {
        Text(
            text = "最近の記録",
            modifier = Modifier.padding(bottom = Spacing.s),
            color = Palette.accent,
            style = textFont(
                style = FontTextStyle.caption,
                weight = FontWeight.SemiBold,
            ),
        )

        if (model.output.isFailed) {
            return@Column LoadFailedPlaceholder(onRetry = model::retry)
        }

        if (model.output.showsNoRecords) {
            EmptyPlaceholder(
                icon = R.drawable.ic_edit,
                text = "まだ記録がありません",
                onRecord = onAddEntry,
            )
        }

        days.forEach { day ->
            RecentDay(
                day = day,
                onOpenEntry = onOpenEntry,
            )
        }
    }
}

@Composable
private fun RecentDay(
    day: HomeRecentDay,
    onOpenEntry: (Identifier<Entry>) -> Unit,
) {
    Text(
        text = day.title,
        modifier = Modifier.padding(
            top = 12.dp,
            bottom = 4.dp,
        ),
        color = Palette.subtext,
        style = textFont(
            style = FontTextStyle.caption,
            weight = FontWeight.SemiBold,
        ),
    )

    day.rows.forEach { row ->
        Hairline()

        EntryItemRow(
            item = row,
            onOpen = { onOpenEntry(row.id) },
        )
    }
}
