package com.yossibank.kakeibot.features.screens.settings.recurring

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.designsystem.components.surface.card
import com.yossibank.kakeibot.designsystem.theme.Emphasis
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.FontTextStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.opacity
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.screens.settings.recurring.RecurringEditModel
import com.yossibank.kakeibot.featuremodels.shared.model.EditFlow
import com.yossibank.kakeibot.featuremodels.shared.model.perform
import com.yossibank.kakeibot.features.shared.settingsparts.input.RoundIconButton

@Composable
internal fun EditActions(model: RecurringEditModel) {
    if (model.flow.output.isEditing) {
        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.s)) {
            HideButton(
                isHidden = model.flow.output.isHidden,
                onSelect = { model.flow.perform { it.toggleHidden() } },
            )

            RoundIconButton(
                icon = R.drawable.ic_trash,
                onSelect = { model.flow.state.presented.prompt.show(EditFlow.Prompt.delete) },
            )
        }
    }
}

@Composable
internal fun HideButton(
    isHidden: Boolean,
    onSelect: () -> Unit,
) {
    Text(
        text = if (isHidden) "表示する" else "非表示",
        modifier = Modifier
            .height(40.dp)
            .clip(CircleShape)
            .background(Palette.card)
            .border(
                width = 1.dp,
                color = Palette.accent.opacity(Emphasis.muted),
                shape = CircleShape,
            ).clickable(onClick = onSelect)
            .padding(
                horizontal = 14.dp,
                vertical = 10.dp,
            ),
        color = Palette.accent,
        style = textFont(
            size = FontSize.small,
            weight = FontWeight.SemiBold,
        ),
    )
}

@Composable
internal fun DeniedBanner(onOpen: () -> Unit) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .card()
            .clickable(onClick = onOpen)
            .padding(Spacing.l),
        horizontalArrangement = Arrangement.spacedBy(Spacing.m),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            painter = painterResource(R.drawable.ic_bell),
            contentDescription = null,
            modifier = Modifier.size(20.dp),
            tint = Palette.caution,
        )

        Text(
            text = "通知が届かない状態です",
            modifier = Modifier.weight(1f),
            color = Palette.text,
            style = textFont(style = FontTextStyle.subheadline),
        )

        Text(
            text = "許可する",
            color = Palette.accent,
            style = textFont(
                style = FontTextStyle.subheadline,
                weight = FontWeight.SemiBold,
            ),
        )

        Icon(
            painter = painterResource(R.drawable.ic_chevron_right),
            contentDescription = null,
            modifier = Modifier.size(16.dp),
            tint = Palette.accent,
        )
    }
}
