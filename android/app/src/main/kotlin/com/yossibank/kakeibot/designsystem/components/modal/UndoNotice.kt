package com.yossibank.kakeibot.designsystem.components.modal

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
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
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.designsystem.theme.Emphasis
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.LocalThemeStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Radius
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.opacity
import com.yossibank.kakeibot.designsystem.theme.radius
import com.yossibank.kakeibot.designsystem.theme.textFont

@Composable
fun UndoNotice(
    title: String,
    icon: Int,
    modifier: Modifier = Modifier,
    detail: String? = null,
    hint: String? = null,
    tint: Color = Palette.accent,
    onTap: (() -> Unit)? = null,
    onUndo: (() -> Unit)? = null,
) {
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.l))

    Row(
        modifier = modifier
            .fillMaxWidth()
            .clip(shape)
            .background(Palette.panel)
            .border(
                width = 1.dp,
                color = tint.opacity(Emphasis.medium),
                shape = shape,
            ).clickable(
                enabled = onTap != null,
                onClick = { onTap?.invoke() },
            ).padding(
                horizontal = Spacing.l,
                vertical = Spacing.m,
            ),
        horizontalArrangement = Arrangement.spacedBy(Spacing.m),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            painter = painterResource(icon),
            contentDescription = null,
            modifier = Modifier.size(20.dp),
            tint = tint,
        )

        NoticeTexts(
            title = title,
            detail = detail,
            hint = hint,
        )

        if (onUndo != null) {
            UndoButton(onUndo = onUndo)
        }
    }
}

@Composable
private fun RowScope.NoticeTexts(
    title: String,
    detail: String?,
    hint: String?,
) {
    Column(
        modifier = Modifier.weight(1f),
        verticalArrangement = Arrangement.spacedBy(Spacing.xxs),
    ) {
        Text(
            text = title,
            color = Palette.text,
            style = textFont(
                size = FontSize.small,
                weight = FontWeight.SemiBold,
            ),
        )

        if (detail != null) {
            Text(
                text = detail,
                color = Palette.subtext,
                maxLines = 2,
                overflow = TextOverflow.Ellipsis,
                style = textFont(size = FontSize.caption),
            )
        }

        if (hint != null) {
            Text(
                text = hint,
                color = Palette.hint,
                style = textFont(size = FontSize.caption),
            )
        }
    }
}

@Composable
private fun UndoButton(onUndo: () -> Unit) {
    Text(
        text = "取り消す",
        modifier = Modifier
            .clip(CircleShape)
            .border(
                width = 1.dp,
                color = Palette.accent.opacity(Emphasis.muted),
                shape = CircleShape,
            ).clickable(onClick = onUndo)
            .padding(
                horizontal = Spacing.m,
                vertical = Spacing.s,
            ),
        color = Palette.accentStrong,
        style = textFont(
            size = FontSize.small,
            weight = FontWeight.SemiBold,
        ),
    )
}
