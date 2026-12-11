package com.yossibank.kakeibot.designsystem.components.tag

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.designsystem.components.text.FittedText
import com.yossibank.kakeibot.designsystem.theme.Emphasis
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.LocalThemeStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Radius
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.opacity
import com.yossibank.kakeibot.designsystem.theme.radius
import com.yossibank.kakeibot.designsystem.theme.textFont

enum class TagCardStyle {
    plain,
    selected,
    add,
}

enum class TagCardSize(
    internal val font: FontSize,
    internal val height: Dp,
    internal val minWidth: Dp,
    internal val padding: Dp,
    internal val hole: Dp,
    internal val holeTop: Dp,
) {
    regular(
        font = FontSize.caption,
        height = 30.dp,
        minWidth = 56.dp,
        padding = 8.dp,
        hole = 4.dp,
        holeTop = 4.dp,
    ),
    small(
        font = FontSize.micro,
        height = 18.dp,
        minWidth = 0.dp,
        padding = 4.dp,
        hole = 3.dp,
        holeTop = 2.dp,
    ),
}

@Composable
fun TagCard(
    title: String,
    style: TagCardStyle = TagCardStyle.plain,
    modifier: Modifier = Modifier,
    size: TagCardSize = TagCardSize.regular,
) {
    val radius = LocalThemeStyle.current.corner.radius(Radius.xs)
    val shape = RoundedCornerShape(radius)
    val stroke = style.stroke

    val outlined = if (style == TagCardStyle.add) {
        modifier.drawBehind {
            drawRoundRect(
                color = stroke,
                cornerRadius = CornerRadius(radius.toPx()),
                style = Stroke(
                    width = 1.dp.toPx(),
                    pathEffect = PathEffect.dashPathEffect(floatArrayOf(3.dp.toPx(), 2.dp.toPx())),
                ),
            )
        }
    } else {
        modifier
            .background(
                color = style.fill,
                shape = shape,
            ).border(
                width = 1.dp,
                color = stroke,
                shape = shape,
            )
    }

    Box(
        modifier = outlined.defaultMinSize(
            minWidth = size.minWidth,
            minHeight = size.height,
        ),
        contentAlignment = Alignment.Center,
    ) {
        TagHole(
            size = size,
            stroke = stroke,
        )

        FittedText(
            text = title,
            modifier = Modifier.padding(
                start = size.padding,
                end = size.padding,
                top = Spacing.xs,
            ),
            color = style.foreground,
            style = textFont(size = size.font),
        )
    }
}

@Composable
private fun BoxScope.TagHole(
    size: TagCardSize,
    stroke: Color,
) {
    Box(
        modifier = Modifier
            .align(Alignment.TopCenter)
            .padding(top = size.holeTop)
            .size(size.hole)
            .border(
                width = 0.8.dp,
                color = stroke,
                shape = CircleShape,
            ),
    )
}

private val TagCardStyle.foreground: Color
    @Composable get() = when (this) {
        TagCardStyle.plain -> Palette.subtext
        TagCardStyle.selected -> Palette.accentStrong
        TagCardStyle.add -> Palette.accent
    }

private val TagCardStyle.fill: Color
    @Composable get() = when (this) {
        TagCardStyle.plain -> Palette.panel
        TagCardStyle.selected -> Palette.accent.opacity(Emphasis.soft)
        TagCardStyle.add -> Color.Transparent
    }

private val TagCardStyle.stroke: Color
    @Composable get() = when (this) {
        TagCardStyle.plain -> Palette.accent.opacity(Emphasis.muted)
        TagCardStyle.selected -> Palette.accent
        TagCardStyle.add -> Palette.accent.opacity(Emphasis.medium)
    }
