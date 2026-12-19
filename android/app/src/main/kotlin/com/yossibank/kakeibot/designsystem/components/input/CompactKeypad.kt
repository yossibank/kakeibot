package com.yossibank.kakeibot.designsystem.components.input

import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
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

data class CompactKeypadAccessory(
    val title: String,
    val isActive: Boolean,
    val onPress: () -> Unit,
)

@Composable
fun CompactKeypad(
    accessories: List<CompactKeypadAccessory>,
    onKey: (AmountCalculator.Key) -> Unit,
    modifier: Modifier = Modifier,
    keyHeight: Dp = compactMinKeyHeight,
) {
    val height = maxOf(compactMinKeyHeight, keyHeight)
    val shown = accessories.take(compactRows.size - 2)
    val sideCount = shown.size + 1
    val sideHeight = (compactPadHeight(height) - compactRowSpacing * (sideCount - 1)) / sideCount

    Row(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(Spacing.s),
    ) {
        Column(
            modifier = Modifier.weight(3f),
            verticalArrangement = Arrangement.spacedBy(compactRowSpacing),
        ) {
            compactRows.forEach { keys ->
                Row(horizontalArrangement = Arrangement.spacedBy(Spacing.s)) {
                    keys.forEach { key ->
                        DigitKey(
                            key = key,
                            height = height,
                            onKey = onKey,
                            modifier = Modifier.weight(1f),
                        )
                    }
                }
            }
        }

        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(compactRowSpacing),
        ) {
            DeleteKey(
                height = sideHeight,
                onKey = onKey,
            )

            shown.forEach { accessory ->
                AccessoryKey(
                    accessory = accessory,
                    height = sideHeight,
                )
            }
        }
    }
}

fun compactPadHeight(keyHeight: Dp): Dp {
    val count = compactRows.size
    return keyHeight * count + compactRowSpacing * (count - 1)
}

fun compactKeyHeight(filling: Dp): Dp {
    val count = compactRows.size
    return maxOf(compactMinKeyHeight, (filling - compactRowSpacing * (count - 1)) / count)
}

@Composable
private fun DigitKey(
    key: AmountCalculator.Key,
    height: Dp,
    onKey: (AmountCalculator.Key) -> Unit,
    modifier: Modifier = Modifier,
) {
    val title = when (key) {
        is AmountCalculator.Key.Digit -> key.digit.toString()
        AmountCalculator.Key.DoubleZero -> "00"
        AmountCalculator.Key.TripleZero -> "000"
        else -> ""
    }

    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(height)
            .clickable { onKey(key) },
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = title,
            color = Palette.text,
            style = displayFont(size = FontSize.headline),
        )
    }
}

@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun DeleteKey(
    height: Dp,
    onKey: (AmountCalculator.Key) -> Unit,
) {
    val feedback = LocalHapticFeedback.current
    val hasHaptics = LocalThemeStyle.current.haptics
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.m))

    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(height)
            .clip(shape)
            .background(Palette.faint)
            .border(
                width = 1.dp,
                color = Palette.hairline,
                shape = shape,
            ).combinedClickable(
                onLongClick = {
                    if (hasHaptics) {
                        feedback.performHapticFeedback(HapticFeedbackType.LongPress)
                    }

                    onKey(AmountCalculator.Key.Clear)
                },
                onClick = { onKey(AmountCalculator.Key.Delete) },
            ),
        contentAlignment = Alignment.Center,
    ) {
        Icon(
            painter = painterResource(R.drawable.ic_backspace),
            contentDescription = null,
            modifier = Modifier.size(24.dp),
            tint = Palette.text,
        )
    }
}

@Composable
private fun AccessoryKey(
    accessory: CompactKeypadAccessory,
    height: Dp,
) {
    val shape = RoundedCornerShape(LocalThemeStyle.current.corner.radius(Radius.m))
    val fill = if (accessory.isActive) Palette.accent.opacity(Emphasis.soft) else Palette.faint
    val rim = if (accessory.isActive) Palette.accent else Palette.hairline

    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(height)
            .clip(shape)
            .background(fill)
            .border(
                width = 1.dp,
                color = rim,
                shape = shape,
            ).clickable(onClick = accessory.onPress),
        contentAlignment = Alignment.Center,
    ) {
        FittedText(
            text = accessory.title,
            color = if (accessory.isActive) Palette.accentStrong else Palette.text,
            style = textFont(
                size = FontSize.small,
                weight = FontWeight.SemiBold,
            ),
        )
    }
}

private val compactMinKeyHeight = 48.dp
private val compactRowSpacing = 8.dp

private val compactRows: List<List<AmountCalculator.Key>> = listOf(
    listOf(
        AmountCalculator.Key.Digit(1),
        AmountCalculator.Key.Digit(2),
        AmountCalculator.Key.Digit(3),
    ),
    listOf(
        AmountCalculator.Key.Digit(4),
        AmountCalculator.Key.Digit(5),
        AmountCalculator.Key.Digit(6),
    ),
    listOf(
        AmountCalculator.Key.Digit(7),
        AmountCalculator.Key.Digit(8),
        AmountCalculator.Key.Digit(9),
    ),
    listOf(
        AmountCalculator.Key.DoubleZero,
        AmountCalculator.Key.Digit(0),
        AmountCalculator.Key.TripleZero,
    ),
)
