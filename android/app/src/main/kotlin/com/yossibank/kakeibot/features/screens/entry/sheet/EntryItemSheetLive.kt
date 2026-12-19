package com.yossibank.kakeibot.features.screens.entry.sheet

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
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
import com.yossibank.kakeibot.featuremodels.screens.entry.sheet.EntryItemModel
import com.yossibank.kakeibot.featuremodels.shared.amount.AmountText

@Composable
fun EntryItemLiveLine(items: EntryItemModel) {
    val draft = items.state.fields.draft
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.s))

    val nameColor = when {
        draft.trimmedName.isEmpty() -> Palette.hint
        draft.isDiscount -> Palette.negative
        else -> Palette.text
    }

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = Spacing.xs)
            .clip(shape)
            .background(Palette.paper)
            .background(Palette.accent.opacity(Emphasis.subtle))
            .border(
                width = 1.dp,
                color = Palette.accent,
                shape = shape,
            ).clickable(onClick = items::showName)
            .padding(Spacing.m),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (items.output.isReduced(draft.lineItem)) {
            ReducedMark()
        }

        FittedText(
            text = draft.trimmedName.ifEmpty { "品名" },
            color = nameColor,
            style = textFont(
                size = FontSize.small,
                weight = FontWeight.Bold,
            ),
        )

        if (items.output.isNaming) {
            Box(
                modifier = Modifier
                    .size(
                        width = 2.dp,
                        height = 16.dp,
                    ).background(Palette.accent),
            )
        }

        if (draft.isDiscount) {
            DiscountBadge()
        }

        Spacer(modifier = Modifier.weight(1f))

        LiveAmount(items = items)
    }
}

@Composable
private fun LiveAmount(items: EntryItemModel) {
    val draft = items.state.fields.draft

    if (draft.hasPrice) {
        FittedText(
            text = AmountText.text(draft.lineAmount.toInt()),
            color = if (draft.isDiscount) Palette.negative else Palette.accentStrong,
            style = displayFont(
                size = FontSize.body,
                weight = FontWeight.Bold,
            ),
        )
    } else {
        Box(
            modifier = Modifier
                .width(44.dp)
                .height(2.dp)
                .clip(CircleShape)
                .background(Palette.outline),
        )
    }
}
