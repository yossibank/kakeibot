package com.yossibank.kakeibot.features.screens.entry.sheet

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.designsystem.components.input.PlaceholderTextField
import com.yossibank.kakeibot.designsystem.components.input.SegmentSwitch
import com.yossibank.kakeibot.designsystem.components.surface.Hairline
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
import com.yossibank.kakeibot.featuremodels.screens.entry.model.hasItemAdjustment
import com.yossibank.kakeibot.featuremodels.screens.entry.model.itemCount
import com.yossibank.kakeibot.featuremodels.screens.entry.model.itemTotals
import com.yossibank.kakeibot.featuremodels.screens.entry.model.setTaxIncluded
import com.yossibank.kakeibot.featuremodels.screens.entry.sheet.EntryItemModel
import com.yossibank.kakeibot.featuremodels.shared.amount.AmountText
import com.yossibank.kakeibot.featuremodels.shared.period.PeriodText

@Composable
fun EntryItemReceipt(
    model: EntryModel,
    items: EntryItemModel,
) {
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.s))

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(shape)
            .background(Palette.paper)
            .border(
                width = 1.dp,
                color = Palette.paperEdge,
                shape = shape,
            ).padding(
                horizontal = Spacing.xl,
                vertical = Spacing.xxl,
            ),
        verticalArrangement = Arrangement.spacedBy(Spacing.m),
    ) {
        ReceiptHeader(model = model)

        ReceiptLines(
            model = model,
            items = items,
        )

        if (items.output.showsBreakdown) {
            Breakdown(
                model = model,
                items = items,
            )
        }

        Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Hairline(color = Palette.outline)
            Hairline(color = Palette.outline)
        }

        TotalLine(
            model = model,
            items = items,
        )
    }
}

@Composable
private fun ReceiptHeader(model: EntryModel) {
    val date = model.state.fields.form.date

    Column(
        modifier = Modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.s),
    ) {
        PlaceholderTextField(
            value = model.state.store,
            onChange = model.state::setStore,
            placeholder = "店名を入れる",
            style = displayFont(
                size = FontSize.headline,
                weight = FontWeight.Bold,
            ).copy(textAlign = TextAlign.Center),
            modifier = Modifier.fillMaxWidth(),
        )

        Row(
            horizontalArrangement = Arrangement.spacedBy(Spacing.m),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Hairline(
                modifier = Modifier.weight(1f),
                color = Palette.outline,
            )

            Text(
                text = "${date.year}/${PeriodText.weekdayDate(date)}",
                color = Palette.accent,
                style = textFont(
                    size = FontSize.caption,
                    weight = FontWeight.Medium,
                ),
            )

            Hairline(
                modifier = Modifier.weight(1f),
                color = Palette.outline,
            )
        }
    }
}

@Composable
private fun Breakdown(
    model: EntryModel,
    items: EntryItemModel,
) {
    val totals = model.output.itemTotals

    Column(verticalArrangement = Arrangement.spacedBy(Spacing.m)) {
        Hairline(color = Palette.paperEdge)

        SummaryLine(
            title = "小計",
            amount = totals.subtotal,
        )

        if (totals.taxes.isNotEmpty()) {
            TaxModeLine(model = model)

            totals.taxes.forEach { tax ->
                val title = if (model.state.fields.form.taxIncluded) "内消費税" else "消費税"

                SummaryLine(
                    title = "${tax.rate.rawValue}%対象 ${AmountText.text(tax.base.toInt())}",
                    amount = null,
                    detail = "$title ${AmountText.text(tax.amount.toInt())}",
                )
            }
        }

        if (model.output.hasItemAdjustment) {
            AdjustmentLine(model = model)
        }

        if (items.output.marksReduced) {
            Text(
                text = "※ は軽減税率（8%）の品目",
                color = Palette.subtext,
                style = textFont(size = FontSize.micro),
            )
        }
    }
}

@Composable
private fun TaxModeLine(model: EntryModel) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(
            text = "税の計算",
            modifier = Modifier.weight(1f),
            color = Palette.subtext,
            style = textFont(size = FontSize.caption),
        )

        SegmentSwitch(
            selection = model.state.fields.form.taxIncluded,
            options = listOf(false to "外税", true to "内税"),
            onSelect = model::setTaxIncluded,
        )
    }
}

@Composable
private fun TotalLine(
    model: EntryModel,
    items: EntryItemModel,
) {
    val isInputting = items.output.isInputting
    val count = if (isInputting) items.output.liveCount else model.output.itemCount
    val total = if (isInputting) items.output.liveTotal else model.output.amount.toLong()

    Row(
        horizontalArrangement = Arrangement.spacedBy(Spacing.s),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = "合計",
            color = Palette.text,
            style = displayFont(
                size = FontSize.small,
                weight = FontWeight.Bold,
            ),
        )

        Text(
            text = "${count}点",
            modifier = Modifier
                .clip(CircleShape)
                .background(Palette.accent.opacity(Emphasis.subtle))
                .padding(
                    horizontal = Spacing.s,
                    vertical = Spacing.xxs,
                ),
            color = Palette.accentStrong,
            style = textFont(
                size = FontSize.micro,
                weight = FontWeight.SemiBold,
            ),
        )

        if (!isInputting && !model.output.hasItemAdjustment) {
            BreakdownToggle(items = items)
        }

        Spacer(modifier = Modifier.weight(1f))

        FittedText(
            text = AmountText.text(total.toInt()),
            color = Palette.accentStrong,
            style = displayFont(
                size = FontSize.title,
                weight = FontWeight.Bold,
            ),
            floor = 0.5,
        )
    }
}

@Composable
private fun BreakdownToggle(items: EntryItemModel) {
    val isOpen = items.state.presented.isBreakdownOpen

    Row(
        modifier = Modifier
            .clip(CircleShape)
            .clickable(onClick = items.state.presented::toggleBreakdown)
            .padding(Spacing.xs),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xxs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = "内訳",
            color = Palette.accent,
            style = textFont(size = FontSize.micro),
        )

        Icon(
            painter = painterResource(R.drawable.ic_chevron_right),
            contentDescription = null,
            modifier = Modifier
                .size(12.dp)
                .rotate(if (isOpen) -90f else 90f),
            tint = Palette.accent,
        )
    }
}
