package com.yossibank.kakeibot.features.screens.settings.recurring

import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectDragGesturesAfterLongPress
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import androidx.compose.ui.zIndex
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.designsystem.theme.FontTextStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.screens.settings.recurring.RecurringRow
import kotlin.math.roundToInt

@Composable
fun RecurringHiddenSection(
    rows: List<RecurringRow>,
    isOpen: Boolean,
    onToggle: () -> Unit,
    onDeleteAll: () -> Unit,
    onEdit: (Identifier<Recurring>) -> Unit,
    onShow: (Identifier<Recurring>) -> Unit,
) {
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.m)) {
        HiddenHeader(
            count = rows.size,
            isOpen = isOpen,
            onToggle = onToggle,
            onDeleteAll = onDeleteAll,
        )

        if (isOpen) {
            rows.forEach { row ->
                HiddenRow(
                    row = row,
                    onEdit = { onEdit(row.id) },
                    onShow = { onShow(row.id) },
                )
            }
        }
    }
}

@Composable
private fun HiddenHeader(
    count: Int,
    isOpen: Boolean,
    onToggle: () -> Unit,
    onDeleteAll: () -> Unit,
) {
    Column(verticalArrangement = Arrangement.spacedBy(Spacing.xxs)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            ToggleButton(
                count = count,
                isOpen = isOpen,
                onToggle = onToggle,
            )

            if (isOpen) {
                DeleteAllButton(onDeleteAll = onDeleteAll)
            }
        }

        if (isOpen) {
            Text(
                text = "長押しで上に動かすと戻せます",
                color = Palette.subtext,
                style = textFont(style = FontTextStyle.caption2),
            )
        }
    }
}

@Composable
private fun RowScope.ToggleButton(
    count: Int,
    isOpen: Boolean,
    onToggle: () -> Unit,
) {
    Row(
        modifier = Modifier
            .weight(1f)
            .heightIn(min = 32.dp)
            .clickable(onClick = onToggle),
        horizontalArrangement = Arrangement.spacedBy(Spacing.s),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            painter = painterResource(R.drawable.ic_chevron_right),
            contentDescription = null,
            modifier = Modifier
                .size(16.dp)
                .rotate(if (isOpen) 90f else 0f),
            tint = Palette.accent,
        )

        Text(
            text = "非表示の固定費（$count）",
            color = Palette.accent,
            style = textFont(
                style = FontTextStyle.caption,
                weight = FontWeight.SemiBold,
            ),
        )
    }
}

@Composable
private fun DeleteAllButton(onDeleteAll: () -> Unit) {
    Row(
        modifier = Modifier
            .heightIn(min = 32.dp)
            .clickable(onClick = onDeleteAll),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            painter = painterResource(R.drawable.ic_trash),
            contentDescription = null,
            modifier = Modifier.size(14.dp),
            tint = Palette.negative,
        )

        Text(
            text = "まとめて削除",
            color = Palette.negative,
            style = textFont(style = FontTextStyle.caption),
        )
    }
}

@Composable
private fun HiddenRow(
    row: RecurringRow,
    onEdit: () -> Unit,
    onShow: () -> Unit,
) {
    val layout = remember { Layout() }
    val reach = with(LocalDensity.current) { recurringRowHeight.toPx() }

    RecurringRowCard(
        row = row,
        isPaused = true,
        modifier = Modifier
            .zIndex(if (layout.dragY != 0f) 1f else 0f)
            .offset { IntOffset(0, layout.dragY.roundToInt()) }
            .alpha(if (layout.dragY != 0f) 1f else 0.5f)
            .clickable(onClick = onEdit)
            .pointerInput(row.id) {
                detectDragGesturesAfterLongPress(
                    onDragEnd = {
                        if (layout.dragY < -reach) {
                            onShow()
                        }

                        layout.dragY = 0f
                    },
                    onDragCancel = { layout.dragY = 0f },
                ) { change, amount ->
                    change.consume()
                    layout.dragY = minOf(layout.dragY + amount.y, 0f)
                }
            },
    )
}

private class Layout {
    var dragY: Float by mutableFloatStateOf(0f)
}
