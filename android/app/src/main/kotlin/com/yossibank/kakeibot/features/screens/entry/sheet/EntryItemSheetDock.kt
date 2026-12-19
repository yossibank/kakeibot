package com.yossibank.kakeibot.features.screens.entry.sheet

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.designsystem.components.input.PlaceholderTextField
import com.yossibank.kakeibot.designsystem.components.text.FittedText
import com.yossibank.kakeibot.designsystem.theme.Emphasis
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.LocalThemeStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Radius
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.displayFont
import com.yossibank.kakeibot.designsystem.theme.opacity
import com.yossibank.kakeibot.designsystem.theme.radius
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.itemNameSuggestions
import com.yossibank.kakeibot.featuremodels.screens.entry.sheet.EntryItemModel
import com.yossibank.kakeibot.featuremodels.shared.amount.AmountText

@Composable
fun EntryItemDock(
    model: EntryModel,
    items: EntryItemModel,
) {
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.l))
    val suggestions = model.output.itemNameSuggestions(items.state.fields.draft.name)

    Column(
        modifier = Modifier.padding(Spacing.l),
        verticalArrangement = Arrangement.spacedBy(Spacing.s),
    ) {
        if (items.output.isNaming && suggestions.isNotEmpty()) {
            EntryItemSuggestions(
                suggestions = suggestions,
                onChoose = { items.choose(it, model) },
            )
        }

        Row(
            horizontalArrangement = Arrangement.spacedBy(Spacing.s),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Row(
                modifier = Modifier
                    .weight(1f)
                    .clip(shape)
                    .background(Palette.faint)
                    .border(
                        width = 0.75.dp,
                        color = Palette.outline,
                        shape = shape,
                    ).padding(Spacing.xs),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                NameSlot(
                    items = items,
                    model = model,
                )

                Seam()

                AmountSlot(
                    items = items,
                    model = model,
                )
            }

            GoButton(
                model = model,
                items = items,
            )
        }
    }
}

@Composable
private fun RowScope.NameSlot(
    items: EntryItemModel,
    model: EntryModel,
) {
    val focus = LocalFocusManager.current
    val requester = remember { FocusRequester() }
    val draft = items.state.fields.draft
    val isNaming = items.output.isNaming
    val keyboard = LocalSoftwareKeyboardController.current

    LaunchedEffect(isNaming) {
        if (isNaming) {
            requester.requestFocus()
        } else {
            focus.clearFocus()
        }
    }

    LaunchedEffect(items.state.presented.isNameSubmitted) {
        if (items.takeNameSubmission() && items.output.isNaming) {
            requester.requestFocus()
            keyboard?.show()
        }
    }

    Slot(
        number = 1,
        title = "品名",
        isActive = isNaming,
        onTap = items::showName,
    ) {
        if (isNaming) {
            PlaceholderTextField(
                value = draft.name,
                onChange = items.state::setName,
                placeholder = "品名を入れる",
                style = textFont(
                    size = FontSize.small,
                    weight = FontWeight.Bold,
                ),
                modifier = Modifier
                    .fillMaxWidth()
                    .focusRequester(requester),
                onDone = { items.submitName(model) },
            )
        } else {
            FittedText(
                text = draft.trimmedName,
                color = if (draft.isDiscount) Palette.negative else Palette.text,
                style = textFont(
                    size = FontSize.small,
                    weight = FontWeight.Bold,
                ),
            )
        }
    }
}

@Composable
private fun RowScope.AmountSlot(
    items: EntryItemModel,
    model: EntryModel,
) {
    val draft = items.state.fields.draft

    Slot(
        number = 2,
        title = "金額",
        isActive = !items.output.isNaming,
        onTap = {
            items.state.enter(EntryItemModel.Target.unit)
            items.showAmount(model)
        },
    ) {
        if (draft.hasPrice) {
            Row(
                horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
                verticalAlignment = Alignment.Bottom,
            ) {
                FittedText(
                    text = AmountText.text(draft.unit.amount),
                    modifier = Modifier.alignByBaseline(),
                    color = if (draft.isDiscount) Palette.negative else Palette.text,
                    style = displayFont(
                        size = FontSize.small,
                        weight = FontWeight.Bold,
                    ),
                )

                Text(
                    text = "× ${draft.quantityValue}",
                    modifier = Modifier.alignByBaseline(),
                    color = Palette.subtext,
                    style = textFont(size = FontSize.caption),
                )
            }
        } else {
            Box(
                modifier = Modifier
                    .width(36.dp)
                    .height(2.dp)
                    .clip(CircleShape)
                    .background(Palette.outline),
            )
        }
    }
}

@Composable
private fun RowScope.Slot(
    number: Int,
    title: String,
    isActive: Boolean,
    onTap: () -> Unit,
    content: @Composable () -> Unit,
) {
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.m))
    val fill = if (isActive) Palette.paper else Color.Transparent
    val rim = if (isActive) Palette.accent else Color.Transparent

    Column(
        modifier = Modifier
            .weight(1f)
            .heightIn(min = slotHeight)
            .clip(shape)
            .background(fill)
            .border(
                width = 1.dp,
                color = rim,
                shape = shape,
            ).clickable(onClick = onTap)
            .padding(
                horizontal = Spacing.m,
                vertical = Spacing.s,
            ),
        verticalArrangement = Arrangement.spacedBy(Spacing.xs),
    ) {
        Row(
            horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            SlotNumber(
                number = number,
                isActive = isActive,
            )

            Text(
                text = title,
                color = if (isActive) Palette.accent else Palette.subtext,
                style = textFont(
                    size = FontSize.micro,
                    weight = FontWeight.SemiBold,
                ),
            )
        }

        Box(
            modifier = Modifier.height(slotValueHeight),
            contentAlignment = Alignment.CenterStart,
        ) {
            content()
        }
    }
}

@Composable
private fun SlotNumber(
    number: Int,
    isActive: Boolean,
) {
    val fill = if (isActive) Palette.accent else Color.Transparent
    val rim = if (isActive) Palette.accent else Palette.outline

    Box(
        modifier = Modifier
            .size(18.dp)
            .clip(CircleShape)
            .background(fill)
            .border(
                width = 0.75.dp,
                color = rim,
                shape = CircleShape,
            ),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = "$number",
            color = if (isActive) Palette.backgroundBottom else Palette.subtext,
            style = displayFont(
                size = FontSize.micro,
                weight = FontWeight.Bold,
            ),
        )
    }
}

@Composable
private fun Seam() {
    Box(
        modifier = Modifier
            .padding(horizontal = Spacing.xs)
            .width(1.dp)
            .height(slotHeight - 16.dp)
            .background(Palette.outline),
    )
}

@Composable
private fun GoButton(
    model: EntryModel,
    items: EntryItemModel,
) {
    val focus = LocalFocusManager.current
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.l))
    val isNaming = items.output.isNaming
    val isEnabled = if (isNaming) items.output.canShowAmount else items.output.canSubmit
    val fill = if (isEnabled) Palette.accent else Palette.accent.opacity(Emphasis.muted)

    val icon = when {
        isNaming -> R.drawable.ic_arrow_forward
        items.state.fields.draft.editing == null -> R.drawable.ic_plus
        else -> R.drawable.ic_check
    }

    Column(
        modifier = Modifier
            .width(goWidth)
            .heightIn(min = slotHeight + 8.dp)
            .clip(shape)
            .background(fill)
            .clickable(enabled = isEnabled) {
                if (isNaming) {
                    items.showAmount(model)
                } else {
                    val isEditing = items.state.fields.draft.editing != null

                    focus.clearFocus()
                    items.submit(model)

                    if (isEditing) {
                        items.state.close()
                    }
                }
            },
        verticalArrangement = Arrangement.spacedBy(
            space = Spacing.xs,
            alignment = Alignment.CenterVertically,
        ),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Icon(
            painter = painterResource(icon),
            contentDescription = null,
            modifier = Modifier.size(18.dp),
            tint = Palette.backgroundBottom,
        )

        Text(
            text = if (isNaming) "次へ" else items.output.submitTitle,
            color = Palette.backgroundBottom,
            style = textFont(
                size = FontSize.caption,
                weight = FontWeight.Bold,
            ),
        )
    }
}

private val slotHeight = 56.dp
private val slotValueHeight = 22.dp
private val goWidth = 72.dp
