package com.yossibank.kakeibot.features.screens.entry.sheet

import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.designsystem.components.button.CircleIconButton
import com.yossibank.kakeibot.designsystem.components.modal.DiscardDialog
import com.yossibank.kakeibot.designsystem.theme.Emphasis
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.LocalThemeStyle
import com.yossibank.kakeibot.designsystem.theme.Metrics
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Radius
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.opacity
import com.yossibank.kakeibot.designsystem.theme.radius
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModel
import com.yossibank.kakeibot.featuremodels.screens.entry.sheet.EntryItemModel
import com.yossibank.kakeibot.featuremodels.screens.entry.sheet.scrollToLive

@Composable
fun EntryItemSheet(
    model: EntryModel,
    onClose: () -> Unit,
) {
    val items = model.state.submodels.items
    val focus = LocalFocusManager.current

    val finish = {
        if (items.finish(model)) {
            onClose()
        }
    }

    LaunchedEffect(items) {
        items.showSwipeHint(model)
    }

    BackHandler {
        if (items.output.isInputting) {
            focus.clearFocus()
            items.state.close()
        } else {
            finish()
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Palette.background)
            .pointerInput(Unit) {}
            .statusBarsPadding()
            .navigationBarsPadding()
            .imePadding(),
    ) {
        SheetHeader(
            items = items,
            onRestore = { items.restoreLast(model) },
            onFinish = finish,
        )

        ReceiptScroll(
            model = model,
            modifier = Modifier.weight(1f),
        )

        SheetBottom(model = model)
    }

    if (items.state.presented.overlay.isShowing(EntryItemModel.Overlay.discard)) {
        DiscardDialog(
            onDiscard = {
                items.state.presented.overlay.closeAll()
                onClose()
            },
            onKeep = items.state.presented.overlay::closeAll,
        )
    }
}

@Composable
private fun ReceiptScroll(
    model: EntryModel,
    modifier: Modifier = Modifier,
) {
    val items = model.state.submodels.items
    val focus = LocalFocusManager.current

    Column(
        modifier = modifier
            .verticalScroll(rememberScrollState())
            .clickable(
                interactionSource = null,
                indication = null,
            ) {
                focus.clearFocus()
                items.state.close()
            }.padding(
                start = Spacing.xl,
                end = Spacing.xl,
                top = Spacing.xxl,
                bottom = Spacing.l,
            ),
    ) {
        EntryItemReceipt(
            model = model,
            items = items,
        )
    }
}

@Composable
private fun SheetBottom(model: EntryModel) {
    val items = model.state.submodels.items

    if (items.output.isInputting) {
        EntryItemSlip(
            model = model,
            items = items,
        )
    } else {
        AddBar(
            onAdd = {
                items.startAdding(model)
                items.scrollToLive()
            },
        )
    }
}

@Composable
private fun SheetHeader(
    items: EntryItemModel,
    onRestore: () -> Unit,
    onFinish: () -> Unit,
) {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .padding(
                start = Spacing.xl,
                end = Spacing.xl,
                top = Spacing.xl,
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

        Row(
            modifier = Modifier.align(Alignment.CenterEnd),
            horizontalArrangement = Arrangement.spacedBy(Spacing.s),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            AnimatedVisibility(
                visible = items.output.canRestore,
                enter = scaleIn() + fadeIn(),
                exit = scaleOut() + fadeOut(),
            ) {
                UndoButton(
                    count = items.output.cancelledCount,
                    onRestore = onRestore,
                )
            }

            DoneButton(onFinish = onFinish)
        }
    }
}

@Composable
private fun UndoButton(
    count: Int,
    onRestore: () -> Unit,
) {
    Box {
        CircleIconButton(
            icon = R.drawable.ic_undo,
            onClick = onRestore,
            size = 40.dp,
            iconSize = 20.dp,
        )

        Text(
            text = "$count",
            modifier = Modifier
                .align(Alignment.TopEnd)
                .offset(
                    x = 4.dp,
                    y = (-4).dp,
                ).defaultMinSize(
                    minWidth = badgeSize,
                    minHeight = badgeSize,
                ).clip(CircleShape)
                .background(Palette.negative)
                .padding(horizontal = Spacing.xs),
            color = Palette.paper,
            style = textFont(
                size = FontSize.micro,
                weight = FontWeight.Bold,
            ),
        )
    }
}

@Composable
private fun DoneButton(onFinish: () -> Unit) {
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.m))

    Row(
        modifier = Modifier
            .height(40.dp)
            .clip(shape)
            .background(Palette.card)
            .background(Palette.accent.opacity(Emphasis.subtle))
            .border(
                width = 0.75.dp,
                color = Palette.outline,
                shape = shape,
            ).clickable(onClick = onFinish)
            .padding(horizontal = Spacing.m),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            painter = painterResource(R.drawable.ic_check),
            contentDescription = null,
            modifier = Modifier.size(14.dp),
            tint = Palette.accentStrong,
        )

        Text(
            text = "完了",
            color = Palette.accentStrong,
            style = textFont(
                size = FontSize.small,
                weight = FontWeight.Bold,
            ),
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

private val badgeSize = 20.dp
