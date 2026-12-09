package com.yossibank.kakeibot.features.screens.entry.parts

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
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
import com.yossibank.kakeibot.designsystem.theme.Emphasis
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.opacity
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.TransferRoute
import com.yossibank.kakeibot.featuremodels.screens.entry.model.frequentRoutes
import com.yossibank.kakeibot.featuremodels.screens.entry.model.wallet
import com.yossibank.kakeibot.featuremodels.shared.amount.AmountText

@Composable
internal fun EntryTransferRoutes(model: EntryModel) {
    val routes = model.output.frequentRoutes

    if (routes.isEmpty()) {
        return
    }

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .horizontalScroll(rememberScrollState()),
        horizontalArrangement = Arrangement.spacedBy(Spacing.s),
    ) {
        routes.forEach { route ->
            RouteChip(
                model = model,
                route = route,
            )
        }
    }
}

@Composable
internal fun PayOffButton(
    remaining: Long,
    onSelect: () -> Unit,
) {
    Row(
        modifier = Modifier
            .height(40.dp)
            .clip(CircleShape)
            .border(
                width = 1.dp,
                color = Palette.accent.opacity(Emphasis.medium),
                shape = CircleShape,
            ).clickable(onClick = onSelect)
            .padding(horizontal = Spacing.l),
        horizontalArrangement = Arrangement.spacedBy(6.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            painter = painterResource(R.drawable.ic_check),
            contentDescription = null,
            modifier = Modifier.size(16.dp),
            tint = Palette.accent,
        )

        Text(
            text = "残り ${AmountText.text(remaining.toInt())} をまとめて返す",
            color = Palette.accent,
            style = textFont(
                size = FontSize.small,
                weight = FontWeight.SemiBold,
            ),
        )
    }
}

@Composable
private fun RouteChip(
    model: EntryModel,
    route: TransferRoute,
) {
    val isApplied =
        model.state.fields.form.walletId == route.walletId &&
            model.state.fields.form.toWalletId == route.toWalletId

    val fill = if (isApplied) Palette.accent.opacity(Emphasis.soft) else Color.Transparent
    val rim = if (isApplied) Palette.accent else Palette.accent.opacity(Emphasis.muted)
    val style = textFont(size = FontSize.caption)

    Row(
        modifier = Modifier
            .height(32.dp)
            .clip(CircleShape)
            .background(fill)
            .border(
                width = 1.dp,
                color = rim,
                shape = CircleShape,
            ).clickable { model.state.applyRoute(route) }
            .padding(horizontal = Spacing.m),
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = model.output.wallet(of = route.walletId)?.name ?: "",
            color = Palette.text,
            style = style,
        )

        Icon(
            painter = painterResource(R.drawable.ic_chevron_right),
            contentDescription = null,
            modifier = Modifier.size(12.dp),
            tint = Palette.accent,
        )

        Text(
            text = model.output.wallet(of = route.toWalletId)?.name ?: "",
            color = Palette.text,
            style = style,
        )
    }
}
