package com.yossibank.kakeibot.features.screens.tabs.assets.view

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.designsystem.components.icon.IconTile
import com.yossibank.kakeibot.designsystem.components.notice.noticeBanner
import com.yossibank.kakeibot.designsystem.components.surface.Hairline
import com.yossibank.kakeibot.designsystem.components.surface.card
import com.yossibank.kakeibot.designsystem.components.text.AmountText
import com.yossibank.kakeibot.designsystem.components.text.FittedText
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.FontTextStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.displayFont
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.screens.settings.wallets.title
import com.yossibank.kakeibot.featuremodels.screens.tabs.assets.model.AssetsModel
import com.yossibank.kakeibot.featuremodels.shared.amount.clamped
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.features.shared.tab.TabScreen
import com.yossibank.kakeibot.features.shared.tab.rememberTabModel

@Composable
fun AssetsView(
    parts: ScreenParts,
    today: LocalDate,
) {
    val model = rememberTabModel(parts, today) { round ->
        AssetsModel(
            parts = parts,
            today = today,
            round = round,
        )
    }

    TabScreen(model = model) {
        item(key = "title") {
            Text(
                text = "資産",
                color = Palette.accentStrong,
                style = displayFont(size = FontSize.headline),
            )
        }

        noticeBanner(notice = model.state.notices.error)

        item(key = "total") {
            TotalCard(model = model)
        }

        if (model.output.assets.isNotEmpty()) {
            item(key = "assets") {
                WalletCard(
                    title = "資産",
                    rows = model.output.assets,
                )
            }
        }

        if (model.output.debts.isNotEmpty()) {
            item(key = "debts") {
                WalletCard(
                    title = "負債",
                    rows = model.output.debts,
                )
            }
        }
    }
}

@Composable
private fun TotalCard(model: AssetsModel) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .card()
            .padding(Spacing.l),
        verticalArrangement = Arrangement.spacedBy(Spacing.s),
    ) {
        Caption(text = "手元のお金")

        AmountText(
            amount = model.output.total.clamped,
            style = displayFont(
                size = FontSize.largeTitle,
                weight = FontWeight.Bold,
            ),
            color = Palette.signed(amount = model.output.total),
        )

        FittedText(
            text = model.output.breakdownText,
            color = Palette.subtext,
            style = textFont(style = FontTextStyle.caption),
        )

        Hairline()

        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                text = "純資産",
                modifier = Modifier.weight(1f),
                color = Palette.subtext,
                style = textFont(style = FontTextStyle.caption),
            )

            AmountText(
                amount = model.output.netWorth.clamped,
                style = displayFont(
                    size = FontSize.body,
                    weight = FontWeight.SemiBold,
                ),
                color = Palette.signed(
                    amount = model.output.netWorth,
                    otherwise = Palette.text,
                ),
            )
        }
    }
}

@Composable
private fun WalletCard(
    title: String,
    rows: List<AssetsModel.Row>,
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .card()
            .padding(horizontal = Spacing.l)
            .padding(
                top = Spacing.m,
                bottom = Spacing.xs,
            ),
    ) {
        Caption(
            text = title,
            modifier = Modifier.padding(bottom = Spacing.s),
        )

        rows.forEach { row ->
            Hairline()

            WalletRow(row = row)
        }
    }
}

@Composable
private fun WalletRow(row: AssetsModel.Row) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .heightIn(min = 56.dp),
        horizontalArrangement = Arrangement.spacedBy(Spacing.m),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        IconTile(
            icon = row.icon,
            size = 32.dp,
        )

        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(Spacing.xxs),
        ) {
            FittedText(
                text = row.name,
                color = Palette.text,
                style = textFont(style = FontTextStyle.subheadline),
            )

            Text(
                text = row.kind.title,
                color = Palette.subtext,
                style = textFont(style = FontTextStyle.caption),
            )
        }

        AmountText(
            amount = row.balance.clamped,
            style = displayFont(size = FontSize.body),
            color = Palette.signed(
                amount = row.balance,
                otherwise = Palette.text,
            ),
        )
    }
}

@Composable
private fun Caption(
    text: String,
    modifier: Modifier = Modifier,
) {
    Text(
        text = text,
        modifier = modifier,
        color = Palette.accent,
        style = textFont(
            style = FontTextStyle.caption,
            weight = FontWeight.SemiBold,
        ),
    )
}
