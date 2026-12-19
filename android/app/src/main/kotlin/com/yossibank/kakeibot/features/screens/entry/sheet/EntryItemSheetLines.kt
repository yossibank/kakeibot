package com.yossibank.kakeibot.features.screens.entry.sheet

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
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
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.relocation.BringIntoViewRequester
import androidx.compose.foundation.relocation.bringIntoViewRequester
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Icon
import androidx.compose.material3.SwipeToDismissBox
import androidx.compose.material3.SwipeToDismissBoxValue
import androidx.compose.material3.Text
import androidx.compose.material3.rememberSwipeToDismissBoxState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.Offset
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
import com.yossibank.kakeibot.featuremodels.screens.entry.sheet.EntryItemModel
import com.yossibank.kakeibot.featuremodels.shared.amount.AmountText
import kotlinx.coroutines.delay

@Composable
internal fun ReceiptLines(
    model: EntryModel,
    items: EntryItemModel,
) {
    Column {
        items.output.lines.forEach { line ->
            key(line.id) {
                ScrolledLine(
                    items = items,
                    lineId = line.id,
                ) {
                    when (line) {
                        is EntryItemModel.Line.Item -> ItemRow(
                            items = items,
                            line = line,
                            onEdit = { items.edit(index = line.index, entry = model) },
                            onRemove = { items.remove(index = line.index, entry = model) },
                            onStrike = { items.strike(index = line.index, entry = model) },
                        )

                        EntryItemModel.Line.Live -> EntryItemLiveLine(items = items)
                    }
                }
            }
        }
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
internal fun ReducedMark() {
    Text(
        text = "※",
        color = Palette.text,
        style = textFont(size = FontSize.caption),
    )
}

@Composable
internal fun DiscountBadge() {
    Text(
        text = "値引",
        modifier = Modifier
            .clip(CircleShape)
            .background(Palette.negative.opacity(Emphasis.subtle))
            .padding(horizontal = Spacing.xs),
        color = Palette.negative,
        style = textFont(
            size = FontSize.micro,
            weight = FontWeight.SemiBold,
        ),
    )
}

@Composable
private fun ScrolledLine(
    items: EntryItemModel,
    lineId: String,
    content: @Composable () -> Unit,
) {
    val requester = remember { BringIntoViewRequester() }

    LaunchedEffect(items.state.outcome.count) {
        val target = items.state.outcome.value ?: return@LaunchedEffect

        if (items.output.lineId(target) == lineId) {
            requester.bringIntoView()
        }
    }

    Box(modifier = Modifier.bringIntoViewRequester(requester)) {
        content()
    }
}

@Composable
private fun ItemRow(
    items: EntryItemModel,
    line: EntryItemModel.Line.Item,
    onEdit: () -> Unit,
    onRemove: () -> Unit,
    onStrike: () -> Unit,
) {
    val state = rememberSwipeToDismissBoxState()
    val isStruck = items.output.isStruck(line.index)

    val peek by animateDpAsState(
        targetValue = if (items.output.isPeeking(line.index)) -peekWidth else 0.dp,
        label = "peek",
    )

    val strike by animateFloatAsState(
        targetValue = if (isStruck) 1f else 0f,
        animationSpec = tween(strikeMillis),
        label = "strike",
    )

    LaunchedEffect(state.currentValue) {
        if (state.currentValue == SwipeToDismissBoxValue.EndToStart) {
            onStrike()
            state.reset()
        }
    }

    LaunchedEffect(isStruck) {
        if (isStruck) {
            delay(strikeMillis.toLong())
            onRemove()
        }
    }

    SwipeToDismissBox(
        state = state,
        enableDismissFromStartToEnd = false,
        backgroundContent = { SwipeBackground() },
    ) {
        Box(modifier = Modifier.offset(x = peek)) {
            ItemLine(
                items = items,
                item = line.item,
                isLit = items.output.isAdded(line.index),
                strike = strike,
                onSelect = onEdit,
            )
        }
    }
}

@Composable
private fun SwipeBackground() {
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
}

@Composable
private fun ItemLine(
    items: EntryItemModel,
    item: EntryItem.Draft,
    isLit: Boolean,
    strike: Float,
    onSelect: () -> Unit,
) {
    val isNegative = item.amount < 0

    val lit by animateColorAsState(
        targetValue = if (isLit) Palette.lit.opacity(Emphasis.subtle) else Color.Transparent,
        label = "lit",
    )

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(Palette.paper)
            .background(lit)
            .clickable(onClick = onSelect)
            .alpha(1f - (1f - Emphasis.medium.rawValue) * strike)
            .struck(
                strike = strike,
                color = Palette.negative,
            )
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
                isReduced = items.output.isReduced(item),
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
    isReduced: Boolean,
) {
    Row(
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (isReduced) {
            ReducedMark()
        }

        FittedText(
            text = item.trimmedName,
            color = Palette.signed(
                amount = item.amount.toLong(),
                otherwise = Palette.text,
            ),
            style = textFont(size = FontSize.small),
        )

        if (item.amount < 0) {
            DiscountBadge()
        }
    }
}

private fun Modifier.struck(
    strike: Float,
    color: Color,
): Modifier = drawWithContent {
    drawContent()

    if (strike > 0f) {
        drawLine(
            color = color,
            start = Offset(0f, size.height / 2),
            end = Offset(size.width * strike, size.height / 2),
            strokeWidth = 1.dp.toPx(),
        )
    }
}

private const val strikeMillis = 200

private val peekWidth = 64.dp
