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
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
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
import com.yossibank.kakeibot.featuremodels.screens.entry.sheet.EntryItemModel

@Composable
fun EntryItemPriceRow(
    model: EntryModel,
    items: EntryItemModel,
) {
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.m))
    val editing = items.state.fields.draft.editing

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .height(priceHeight),
        horizontalArrangement = Arrangement.spacedBy(Spacing.s),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        TaxChoice(items = items)

        Spacer(modifier = Modifier.weight(1f))

        QuantityStepper(items = items)

        if (editing != null) {
            Box(
                modifier = Modifier
                    .size(priceHeight)
                    .clip(shape)
                    .background(Palette.faint)
                    .border(
                        width = 1.dp,
                        color = Palette.negative.opacity(Emphasis.muted),
                        shape = shape,
                    ).clickable(enabled = !items.output.isStriking) {
                        items.remove(index = editing.index, entry = model)
                    },
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    painter = painterResource(R.drawable.ic_trash),
                    contentDescription = null,
                    modifier = Modifier.size(20.dp),
                    tint = Palette.negative,
                )
            }
        }
    }
}

@Composable
private fun TaxChoice(items: EntryItemModel) {
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.m))
    val inner = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.s))

    Row(
        modifier = Modifier
            .clip(shape)
            .background(Palette.faint)
            .border(
                width = 1.dp,
                color = Palette.hairline,
                shape = shape,
            ).padding(Spacing.xs),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
    ) {
        taxRates.forEach { (rate, title) ->
            val isSelected = rate == items.state.fields.draft.taxRate
            val fill = if (isSelected) Palette.accent.opacity(Emphasis.soft) else Color.Transparent
            val rim = if (isSelected) Palette.accent.opacity(Emphasis.muted) else Color.Transparent

            Box(
                modifier = Modifier
                    .height(priceHeight - 8.dp)
                    .clip(inner)
                    .background(fill)
                    .border(
                        width = 0.75.dp,
                        color = rim,
                        shape = inner,
                    ).clickable { items.state.select(taxRate = rate) }
                    .padding(horizontal = Spacing.m),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    text = title,
                    color = if (isSelected) Palette.accentStrong else Palette.subtext,
                    style = textFont(
                        size = FontSize.caption,
                        weight = FontWeight.Medium,
                    ),
                )
            }
        }
    }
}

@Composable
private fun QuantityStepper(items: EntryItemModel) {
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.m))
    val draft = items.state.fields.draft
    val isSelected = draft.target == EntryItemModel.Target.quantity
    val fill = if (isSelected) Palette.accent.opacity(Emphasis.subtle) else Palette.faint
    val rim = if (isSelected) Palette.accent else Palette.hairline

    Row(
        modifier = Modifier
            .height(priceHeight)
            .clip(shape)
            .background(fill)
            .border(
                width = 1.dp,
                color = rim,
                shape = shape,
            ),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        StepButton(
            icon = R.drawable.ic_minus,
            isEnabled = draft.quantityValue > 1,
            onStep = { items.changeQuantity(-1) },
        )

        Box(
            modifier = Modifier
                .widthIn(min = 32.dp)
                .clickable { items.state.enter(EntryItemModel.Target.quantity) },
            contentAlignment = Alignment.Center,
        ) {
            Text(
                text = "${draft.quantityValue}",
                color = if (isSelected) Palette.accentStrong else Palette.text,
                style = displayFont(
                    size = FontSize.small,
                    weight = FontWeight.Bold,
                ),
            )
        }

        StepButton(
            icon = R.drawable.ic_plus,
            isEnabled = true,
            onStep = { items.changeQuantity(1) },
        )
    }
}

@Composable
private fun StepButton(
    icon: Int,
    isEnabled: Boolean,
    onStep: () -> Unit,
) {
    Box(
        modifier = Modifier
            .size(
                width = 40.dp,
                height = priceHeight,
            ).clickable(
                enabled = isEnabled,
                onClick = onStep,
            ),
        contentAlignment = Alignment.Center,
    ) {
        Icon(
            painter = painterResource(icon),
            contentDescription = null,
            modifier = Modifier.size(16.dp),
            tint = if (isEnabled) Palette.text else Palette.hint,
        )
    }
}

private val priceHeight = 44.dp

private val taxRates: List<Pair<AmountCalculator.TaxRate?, String>> = listOf(
    null to "税込",
    AmountCalculator.TaxRate.reduced to "8%",
    AmountCalculator.TaxRate.standard to "10%",
)
