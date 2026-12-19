package com.yossibank.kakeibot.featuremodels.shared.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import kotlinx.coroutines.Job
import kotlin.time.Duration

class TimedNotice<Value : Any>(
    private val wait: ScreenWait,
    private val duration: Duration,
) {
    var current: Value? by mutableStateOf(null)
        private set

    private var count = 0
    private var timer: Job? = null

    fun show(value: Value) {
        count += 1

        val id = count

        current = value
        timer?.cancel()

        timer = wait.after(duration) {
            if (count == id) {
                current = null
            }
        }
    }

    fun clear() {
        timer?.cancel()
        timer = null
        current = null
    }

    fun isShowing(value: Value): Boolean = current == value
}
