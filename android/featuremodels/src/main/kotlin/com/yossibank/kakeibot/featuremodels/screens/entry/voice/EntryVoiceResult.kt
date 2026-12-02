package com.yossibank.kakeibot.featuremodels.screens.entry.voice

import com.yossibank.kakeibot.featuremodels.screens.entry.model.VoiceUndo
import java.util.UUID

data class EntryVoiceResult(
    val outcome: Outcome,
    val count: Int,
    val text: String,
    val undo: VoiceUndo? = null,
    val id: UUID = UUID.randomUUID(),
) {
    enum class Outcome {
        applied,
        missingAmount,
        unheard,
        failed,
        downloading,
        unsupported,
    }

    val title: String
        get() = when (outcome) {
            Outcome.applied -> "声から $count つ入れました"
            Outcome.missingAmount -> "金額が聞き取れませんでした"
            Outcome.unheard -> if (text.isEmpty()) "聞き取れませんでした" else "入れられる項目がありませんでした"
            Outcome.failed -> "声を聞き取れませんでした。もう一度押してください"
            Outcome.downloading -> "日本語の音声認識を準備しています"
            Outcome.unsupported -> "この端末では日本語の音声認識が使えません"
        }

    val message: String?
        get() = if (text.isEmpty()) null else "「$text」"

    val hint: String?
        get() = when (outcome) {
            Outcome.applied -> null
            Outcome.downloading -> "日本語のデータを入れ終えてから、もう一度押してください"
            Outcome.unsupported -> "テンキーで入れてください"
            else -> "もう一度「声」を押して話すか、テンキーで入れてください"
        }

    val canUndo: Boolean
        get() = outcome == Outcome.applied
}
