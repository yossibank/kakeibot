package com.yossibank.kakeibot.featuremodels.screens.entry.voice

import android.content.Context
import android.content.Intent
import android.os.Build
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import com.yossibank.kakeibot.featuremodels.screens.entry.voice.EntryVoiceResult.Outcome

internal object EntryVoiceSpeech {
    private const val language = "ja-JP"
    private const val maxResults = 5
    private const val minRms = -2f
    private const val maxRms = 10f

    fun isAvailable(context: Context): Boolean = Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
        SpeechRecognizer.isOnDeviceRecognitionAvailable(context)

    fun level(rmsdB: Float): Float = ((rmsdB - minRms) / (maxRms - minRms)).coerceIn(0f, 1f)

    fun text(
        candidates: List<String>,
        isReadable: (String) -> Boolean,
    ): String = candidates.map { it.trim() }.firstOrNull(isReadable)
        ?: candidates.firstOrNull()?.trim().orEmpty()

    fun outcome(
        error: Int,
        download: () -> Outcome,
    ): Outcome? = when (error) {
        SpeechRecognizer.ERROR_NO_MATCH,
        SpeechRecognizer.ERROR_SPEECH_TIMEOUT,
        -> Outcome.unheard

        SpeechRecognizer.ERROR_LANGUAGE_UNAVAILABLE -> download()

        SpeechRecognizer.ERROR_LANGUAGE_NOT_SUPPORTED -> Outcome.unsupported

        SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS -> null

        else -> Outcome.failed
    }

    fun download(recognizer: SpeechRecognizer): Outcome {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return Outcome.unsupported
        }

        recognizer.triggerModelDownload(intent(hints = emptyList()))

        return Outcome.downloading
    }

    fun intent(hints: List<String>): Intent =
        Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(
                RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                RecognizerIntent.LANGUAGE_MODEL_FREE_FORM,
            )

            putExtra(RecognizerIntent.EXTRA_LANGUAGE, language)
            putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
            putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
            putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, maxResults)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                putStringArrayListExtra(RecognizerIntent.EXTRA_BIASING_STRINGS, ArrayList(hints))
            }
        }
}
