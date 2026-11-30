package com.yossibank.kakeibot.featuremodels.support

import androidx.compose.runtime.snapshots.Snapshot
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.withContext

object ModelWait {
    private const val timeoutNanos = 5_000_000_000L
    private const val intervalMillis = 5L

    suspend fun until(condition: () -> Boolean) {
        val deadline = System.nanoTime() + timeoutNanos

        while (true) {
            Snapshot.sendApplyNotifications()

            if (condition()) {
                return
            }

            check(System.nanoTime() < deadline) { "待った値にならなかった" }

            withContext(Dispatchers.Default) {
                delay(intervalMillis)
            }
        }
    }
}
