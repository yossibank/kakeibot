package com.yossibank.kakeibot.features.screens.entry.sheet

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Icon
import androidx.compose.material3.SwipeToDismissBox
import androidx.compose.material3.SwipeToDismissBoxValue
import androidx.compose.material3.Text
import androidx.compose.material3.rememberSwipeToDismissBoxState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.core.concepts.entry.EntryItem
import com.yossibank.kakeibot.designsystem.components.text.FittedText
import com.yossibank.kakeibot.designsystem.theme.Emphasis
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.opacity
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.adjustToItems
import com.yossibank.kakeibot.featuremodels.screens.entry.model.canAdjustToItems
import com.yossibank.kakeibot.featuremodels.screens.entry.model.itemAdjustment
import com.yossibank.kakeibot.featuremodels.screens.entry.model.quantityText
import com.yossibank.kakeibot.featuremodels.shared.amount.AmountText

@Composable
internal fun ItemRow(
    item: EntryItem.Draft,
    isEditing: Boolean,
    showsRate: Boolean,
    onSelect: () -> Unit,
    onRemove: () -> Unit,
) {
    val state = rememberSwipeToDismissBoxState()

    LaunchedEffect(state.currentValue) {
        if (state.currentValue == SwipeToDismissBoxValue.EndToStart) {
            onRemove()
        }
    }

    SwipeToDismissBox(
        state = state,
        enableDismissFromStartToEnd = false,
        backgroundContent = {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(Palette.negative),
                contentAlignment = Alignment.CenterEnd,
            ) {
                Icon(
                    painter = painterResource(R.drawable.ic_trash),
                    contentDescription = null,
                    modifier = Modifier
                        .padding(end = Spacing.l)
                        .size(20.dp),
                    tint = Palette.backgroundTop,
                )
            }
        },
    ) {
        ItemLine(
            item = item,
            isEditing = isEditing,
            showsRate = showsRate,
            onSelect = onSelect,
        )
    }
}

@Composable
internal fun SummaryLine(
    title: String,
    amount: Long?,
    detail: String? = null,
) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(
            text = title,
            modifier = Modifier.weight(1f),
            color = Palette.subtext,
            style = textFont(size = FontSize.small),
        )

        Text(
            text = detail ?: AmountText.text(amount?.toInt() ?: 0),
            color = Palette.text,
            style = textFont(size = FontSize.small),
        )
    }
}

@Composable
internal fun AdjustmentLine(model: EntryModel) {
    Row(
        horizontalArrangement = Arrangement.spacedBy(Spacing.s),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = "差額",
            color = Palette.caution,
            style = textFont(size = FontSize.small),
        )

        if (model.output.canAdjustToItems) {
            Box(
                modifier = Modifier
                    .height(32.dp)
                    .clip(CircleShape)
                    .border(
                        width = 1.dp,
                        color = Palette.accent.opacity(Emphasis.medium),
                        shape = CircleShape,
                    ).clickable(onClick = model::adjustToItems)
                    .padding(horizontal = Spacing.m),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    text = "調整",
                    color = Palette.accent,
                    style = textFont(
                        size = FontSize.caption,
                        weight = FontWeight.SemiBold,
                    ),
                )
            }
        }

        Spacer(modifier = Modifier.weight(1f))

        Text(
            text = AmountText.text(model.output.itemAdjustment.toInt()),
            color = Palette.caution,
            style = textFont(size = FontSize.small),
        )
    }
}

@Composable
private fun ItemLine(
    item: EntryItem.Draft,
    isEditing: Boolean,
    showsRate: Boolean,
    onSelect: () -> Unit,
) {
    val isNegative = item.amount < 0
    val fill = if (isEditing) Palette.accent.opacity(Emphasis.subtle) else Color.Transparent

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(Palette.paper)
            .background(fill)
            .clickable(onClick = onSelect)
            .padding(
                horizontal = Spacing.xs,
                vertical = Spacing.s,
            ),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(
            modifier = Modifier
                .weight(1f)
                .padding(start = if (isNegative) Spacing.m else 0.dp),
            verticalArrangement = Arrangement.spacedBy(1.dp),
        ) {
            ItemName(
                item = item,
                showsRate = showsRate,
            )

            item.quantityText()?.let { text ->
                Text(
                    text = text,
                    color = Palette.subtext,
                    style = textFont(size = FontSize.caption),
                )
            }
        }

        Text(
            text = AmountText.text(item.amount),
            color = if (isNegative) Palette.negative else Palette.text,
            style = textFont(size = FontSize.small),
        )
    }
}

@Composable
private fun ItemName(
    item: EntryItem.Draft,
    showsRate: Boolean,
) {
    Row(
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        FittedText(
            text = item.trimmedName,
            color = Palette.signed(
                amount = item.amount.toLong(),
                otherwise = Palette.text,
            ),
            style = textFont(size = FontSize.small),
        )

        val rate = item.taxRate

        if (showsRate && rate != null) {
            Text(
                text = "${rate.rawValue}%",
                color = Palette.subtext,
                style = textFont(size = FontSize.micro),
            )
        }
    }
}
