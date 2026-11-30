package com.yossibank.kakeibot.features.screens.settings.budgets

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.core.concepts.budget.BudgetUsage
import com.yossibank.kakeibot.designsystem.components.budget.carryoverText
import com.yossibank.kakeibot.designsystem.components.budget.tint
import com.yossibank.kakeibot.designsystem.components.surface.card
import com.yossibank.kakeibot.designsystem.components.text.FittedText
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.FontTextStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.screens.settings.budgets.BudgetListModel
import com.yossibank.kakeibot.featuremodels.screens.settings.budgets.recurringText
import com.yossibank.kakeibot.featuremodels.screens.settings.budgets.startText
import com.yossibank.kakeibot.featuremodels.screens.settings.budgets.usage

@Composable
internal fun BudgetTotalCard(
    model: BudgetListModel,
    onEdit: () -> Unit,
    onReset: () -> Unit,
) {
    val usage = model.output.usage(categoryId = null)

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .card()
            .clickable(onClick = onEdit)
            .padding(vertical = 20.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        TotalHeader(model = model)

        Row(
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            AmountValue(
                amount = model.output.totalAmount,
                size = FontSize.largeTitle,
                weight = FontWeight.Bold,
            )

            EditMark()
        }

        AnimatedVisibility(visible = model.output.isCarryoverOn && usage != null) {
            if (usage != null) {
                CarryoverLine(
                    usage = usage,
                    onReset = onReset,
                )
            }
        }

        if (usage != null) {
            UsageLine(
                usage = usage,
                modifier = Modifier.padding(
                    start = 24.dp,
                    top = 4.dp,
                    end = 24.dp,
                ),
            )
        }

        if (model.output.recurringExpense > 0) {
            RecurringLine(model = model)
        }
    }
}

@Composable
private fun TotalHeader(model: BudgetListModel) {
    Column(
        verticalArrangement = Arrangement.spacedBy(4.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(
            text = "月全体",
            color = Palette.accent,
            style = textFont(style = FontTextStyle.caption),
        )

        FittedText(
            text = model.output.startText,
            color = Palette.subtext,
            style = textFont(style = FontTextStyle.caption),
        )
    }
}

@Composable
private fun CarryoverLine(
    usage: BudgetUsage,
    onReset: () -> Unit,
) {
    Row(
        modifier = Modifier.padding(horizontal = 16.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        FittedText(
            text = usage.carryoverText,
            color = Palette.subtext,
            style = textFont(style = FontTextStyle.caption),
        )

        if (usage.carryover != 0L) {
            Text(
                text = "0 に戻す",
                modifier = Modifier
                    .clip(CircleShape)
                    .clickable(onClick = onReset)
                    .card()
                    .padding(
                        horizontal = 10.dp,
                        vertical = 4.dp,
                    ),
                color = Palette.accentStrong,
                style = textFont(
                    size = FontSize.caption,
                    weight = FontWeight.SemiBold,
                ),
            )
        }
    }
}

@Composable
private fun RecurringLine(model: BudgetListModel) {
    Row(
        modifier = Modifier.padding(
            start = 16.dp,
            top = 4.dp,
            end = 16.dp,
        ),
        horizontalArrangement = Arrangement.spacedBy(4.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            painter = painterResource(R.drawable.ic_repeat),
            contentDescription = null,
            modifier = Modifier.size(14.dp),
            tint = Palette.accent,
        )

        FittedText(
            text = model.output.recurringText,
            color = Palette.accent,
            style = textFont(style = FontTextStyle.caption2),
        )
    }
}
