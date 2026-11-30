package com.yossibank.kakeibot.notifications

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.yossibank.kakeibot.appfeature.app.AppModel
import com.yossibank.kakeibot.featuremodels.shared.model.AppStorage
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import java.time.Instant

class NotificationBootReceiver : BroadcastReceiver() {
    override fun onReceive(
        context: Context,
        intent: Intent,
    ) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) {
            return
        }

        val result = goAsync()
        val app = context.applicationContext

        CoroutineScope(Dispatchers.IO).launch {
            var storage: AppStorage? = null

            try {
                val opened = AppStorage.file(app, now = Instant.now())

                storage = opened

                val plan = opened.notificationPlan(today = AppModel.deviceDay())

                NotificationScheduler(app).apply(plan, now = Instant.now())
            } catch (error: CancellationException) {
                throw error
            } catch (_: Exception) {
                return@launch
            } finally {
                storage?.close()
                result.finish()
            }
        }
    }
}
