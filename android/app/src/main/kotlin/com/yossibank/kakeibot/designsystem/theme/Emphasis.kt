package com.yossibank.kakeibot.designsystem.theme

import androidx.compose.ui.graphics.Color

enum class Emphasis(
    val rawValue: Float,
) {
    faint(0.06f),
    subtle(0.12f),
    soft(0.2f),
    muted(0.35f),
    medium(0.55f),
    strong(0.8f),
}

fun Color.opacity(emphasis: Emphasis): Color = copy(alpha = alpha * emphasis.rawValue)
