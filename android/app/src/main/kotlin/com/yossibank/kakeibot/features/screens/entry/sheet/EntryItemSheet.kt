package com.yossibank.kakeibot.features.screens.entry.sheet

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.designsystem.components.button.CircleIconButton
import com.yossibank.kakeibot.designsystem.components.modal.UndoNotice
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.Metrics
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModel
import com.yossibank.kakeibot.featuremodels.screens.entry.sheet.EntryItemModel

@Composable
fun EntryItemSheet(
    model: EntryModel,
    onClose: () -> Unit,
) {
    val items = model.state.submodels.items

    BackHandler {
        if (items.state.presented.isSlipOpen) {
            items.state.close()
        } else {
            onClose()
        }
    }

    Box(modifier = Modifier.fillMaxSize()) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .background(Palette.background)
                .pointerInput(Unit) {}
                .statusBarsPadding()
                .navigationBarsPadding()
                .imePadding(),
        ) {
            SheetHeader(onClose = onClose)

            Column(
                modifier = Modifier
                    .weight(1f)
                    .verticalScroll(rememberScrollState())
                    .padding(
                        horizontal = Spacing.xl,
                        vertical = Spacing.s,
                    ),
            ) {
                EntryItemReceipt(
                    model = model,
                    items = items,
                )
            }

            if (items.state.presented.isSlipOpen) {
                EntryItemSlip(
                    model = model,
                    items = items,
                )
            } else {
                AddBar(onAdd = { items.open(model) })
            }
        }

        ItemUndoNotice(
            model = model,
            items = items,
        )
    }
}

@Composable
private fun SheetHeader(onClose: () -> Unit) {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .padding(
                horizontal = Spacing.xl,
                vertical = Spacing.m,
            ),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = "品目",
            color = Palette.text,
            style = textFont(
                size = FontSize.body,
                weight = FontWeight.SemiBold,
            ),
        )

        CircleIconButton(
            icon = R.drawable.ic_check,
            onClick = onClose,
            modifier = Modifier.align(Alignment.CenterEnd),
            size = 36.dp,
            iconSize = 20.dp,
            fill = SolidColor(Palette.accent),
            tint = Palette.backgroundTop,
        )
    }
}

@Composable
private fun BoxScope.ItemUndoNotice(
    model: EntryModel,
    items: EntryItemModel,
) {
    if (items.state.notices.removed.current != null) {
        UndoNotice(
            title = "品目を消しました",
            icon = R.drawable.ic_trash,
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .navigationBarsPadding()
                .padding(
                    start = Spacing.xl,
                    end = Spacing.xl,
                    bottom = 76.dp,
                ),
            onUndo = { items.restore(model) },
        )
    }
}

@Composable
private fun AddBar(onAdd: () -> Unit) {
    Box(
        modifier = Modifier
            .padding(
                horizontal = Spacing.xl,
                vertical = Spacing.s,
            ).fillMaxWidth()
            .height(Metrics.buttonHeight)
            .clip(CircleShape)
            .background(Palette.accent)
            .clickable(onClick = onAdd),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = "＋ 品目を追加",
            color = Palette.backgroundTop,
            style = textFont(
                size = FontSize.body,
                weight = FontWeight.SemiBold,
            ),
        )
    }
}
