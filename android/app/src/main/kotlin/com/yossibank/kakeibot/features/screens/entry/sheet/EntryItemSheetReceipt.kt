package com.yossibank.kakeibot.features.screens.entry.sheet

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.core.concepts.entry.EntryItemTotal
import com.yossibank.kakeibot.designsystem.components.input.PlaceholderTextField
import com.yossibank.kakeibot.designsystem.components.input.SegmentSwitch
import com.yossibank.kakeibot.designsystem.components.surface.Hairline
import com.yossibank.kakeibot.designsystem.components.text.FittedText
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.LocalThemeStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Radius
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.displayFont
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
    val totals = model.output.itemTotals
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

        Hairline(color = Palette.paperEdge)

        ReceiptItems(
            model = model,
            items = items,
        )

        Hairline(color = Palette.paperEdge)

        ReceiptSummary(
            model = model,
            totals = totals,
        )

        if (model.output.hasItemAdjustment) {
            AdjustmentLine(model = model)
        }

        Hairline(color = Palette.paperEdge)

        ReceiptTotal(model = model)

        ReceiptCount(model = model)
    }
}

@Composable
private fun ReceiptHeader(model: EntryModel) {
    Column(
        modifier = Modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(Spacing.xxs),
    ) {
        val date = model.state.fields.form.date

        Text(
            text = "${date.year}/${PeriodText.weekdayDate(date)}",
            color = Palette.subtext,
            style = textFont(size = FontSize.caption),
        )

        StoreField(model = model)
    }
}

@Composable
private fun ReceiptItems(
    model: EntryModel,
    items: EntryItemModel,
) {
    if (model.state.fields.form.items.isEmpty()) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = Spacing.l),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.xs),
        ) {
            Text(
                text = "品目はまだありません",
                color = Palette.subtext,
                style = textFont(size = FontSize.small),
            )

            Text(
                text = "下の「品目を追加」から追加できます。",
                color = Palette.hint,
                style = textFont(size = FontSize.caption),
            )
        }
    } else {
        Column {
            model.state.fields.form.items.forEachIndexed { index, item ->
                key(index, item) {
                    ItemRow(
                        item = item,
                        isEditing =
                            items.state.presented.isSlipOpen &&
                                items.state.fields.draft.isEditing(index),
                        showsRate =
                            model.state.fields.form.items.map { it.taxRate }.toSet().size > 1,
                        onSelect = { items.edit(index, item) },
                        onRemove = { items.remove(model, index) },
                    )
                }
            }
        }
    }
}

@Composable
private fun ReceiptSummary(
    model: EntryModel,
    totals: EntryItemTotal,
) {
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
private fun ReceiptTotal(model: EntryModel) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(
            text = "合計",
            modifier = Modifier.weight(1f),
            color = Palette.text,
            style = textFont(
                size = FontSize.small,
                weight = FontWeight.SemiBold,
            ),
        )

        FittedText(
            text = AmountText.text(model.output.amount),
            color = Palette.accentStrong,
            style = displayFont(
                size = FontSize.display,
                weight = FontWeight.Bold,
            ),
        )
    }
}

@Composable
private fun ReceiptCount(model: EntryModel) {
    if (model.state.fields.form.items.isNotEmpty()) {
        Row {
            Text(
                text = "お買上点数",
                modifier = Modifier.weight(1f),
                color = Palette.subtext,
                style = textFont(size = FontSize.caption),
            )

            Text(
                text = "${model.output.itemCount}点",
                color = Palette.subtext,
                style = textFont(size = FontSize.caption),
            )
        }
    }
}

@Composable
private fun StoreField(model: EntryModel) {
    val style = textFont(
        size = FontSize.body,
        weight = FontWeight.SemiBold,
    ).copy(textAlign = TextAlign.Center)

    PlaceholderTextField(
        value = model.state.store,
        onChange = model.state::setStore,
        placeholder = "店名を入れる",
        style = style,
        modifier = Modifier.fillMaxWidth(),
    )
}
