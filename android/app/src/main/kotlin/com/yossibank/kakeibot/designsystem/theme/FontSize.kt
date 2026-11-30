package com.yossibank.kakeibot.designsystem.theme

import androidx.compose.ui.text.font.FontFamily
import com.yossibank.kakeibot.core.concepts.theme.ThemeFont
import kotlin.math.max

enum class FontSize(
    val rawValue: Float,
) {
    micro(9f),
    caption(11f),
    small(13f),
    body(16f),
    headline(20f),
    title(28f),
    largeTitle(32f),
    display(40f),
    ;

    companion object {
        const val minimumPoints = 10f

        fun points(
            base: Float,
            scale: Double,
            shared: Double,
        ): Float = (max(base * scale, minimumPoints.toDouble()) * shared).toFloat()
    }
}

enum class FontTextStyle(
    val baseSize: Float,
) {
    largeTitle(34f),
    title(28f),
    title2(22f),
    title3(20f),
    body(17f),
    callout(16f),
    subheadline(15f),
    footnote(13f),
    caption(12f),
    caption2(11f),
}

internal val ThemeFont.family: FontFamily
    get() = when (this) {
        ThemeFont.mincho,
        ThemeFont.textbook,
        ThemeFont.boldMincho,
        ThemeFont.kanaMincho,
        -> FontFamily.Serif

        ThemeFont.gothic,
        ThemeFont.rounded,
        ThemeFont.handwriting,
        ThemeFont.dot,
        ThemeFont.pop,
        ThemeFont.boldGothic,
        -> FontFamily.Default
    }
