package com.yossibank.kakeibot.appfeature.app

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.theme.ThemeLook
import com.yossibank.kakeibot.core.concepts.theme.ThemeStyle
import com.yossibank.kakeibot.featuremodels.shared.model.AppStorage
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenClock
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.notifications.NotificationScheduler
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.time.ZoneId

class AppModel(
    currentDay: () -> LocalDate = ::deviceDay,
    scheduler: NotificationScheduler? = null,
    clock: ScreenClock = ScreenClock.system,
) : ViewModel() {
    val state = State()
    val input = Input(today = currentDay())

    private val runtime = Runtime()

    private val dependencies = Dependencies(
        currentDay = currentDay,
        scheduler = scheduler,
        clock = clock,
    )

    sealed interface Launch {
        data object Opening : Launch

        data class Ready(
            val storage: AppStorage,
            val parts: ScreenParts,
        ) : Launch

        data object Failed : Launch
    }

    class State {
        var launch: Launch by mutableStateOf(Launch.Opening)
            private set

        fun move(to: Launch) {
            launch = to
        }
    }

    class Input(
        today: LocalDate,
    ) {
        var today: LocalDate by mutableStateOf(today)
            private set

        var look: ThemeLook by mutableStateOf(ThemeLook.followsDevice)
            private set

        var style: ThemeStyle by mutableStateOf(ThemeStyle.standard)
            private set

        fun receive(today: LocalDate) {
            this.today = today
        }

        fun receive(look: ThemeLook) {
            this.look = look
        }

        fun receive(style: ThemeStyle) {
            this.style = style
        }
    }

    private class Runtime {
        var opening: Job? = null
        var notifications: Job? = null
    }

    private class Dependencies(
        val currentDay: () -> LocalDate,
        val scheduler: NotificationScheduler?,
        val clock: ScreenClock,
    )

    override fun onCleared() {
        (state.launch as? Launch.Ready)?.storage?.close()
    }

    fun open(openStorage: suspend () -> AppStorage) {
        if (runtime.opening != null || state.launch != Launch.Opening) {
            return
        }

        runtime.opening = viewModelScope.launch {
            var storage: AppStorage? = null

            try {
                val opened = openStorage()

                storage = opened
                generateRecurring(opened)
                input.receive(look = opened.themeLook())
                input.receive(style = opened.style())

                state.move(
                    to = Launch.Ready(
                        storage = opened,
                        parts = opened.parts(clock = dependencies.clock),
                    ),
                )

                observeTheme(opened)
                observeNotifications(opened)
            } catch (error: CancellationException) {
                throw error
            } catch (_: Exception) {
                state.move(to = Launch.Failed)
            } finally {
                if (state.launch !is Launch.Ready) {
                    storage?.close()
                }

                runtime.opening = null
            }
        }
    }

    fun retryOpen(openStorage: suspend () -> AppStorage) {
        if (state.launch != Launch.Failed) {
            return
        }

        state.move(to = Launch.Opening)
        open(openStorage)
    }

    fun refreshDay() {
        input.receive(today = dependencies.currentDay())

        val storage = (state.launch as? Launch.Ready)?.storage ?: return

        viewModelScope.launch {
            generateRecurring(storage)
        }

        observeNotifications(storage)
    }

    private fun observeTheme(storage: AppStorage) {
        viewModelScope.launch {
            storage.themeLookUpdates().collect { input.receive(look = it) }
        }

        viewModelScope.launch {
            storage.styleUpdates().collect { input.receive(style = it) }
        }
    }

    private fun observeNotifications(storage: AppStorage) {
        val scheduler = dependencies.scheduler ?: return
        val day = input.today

        runtime.notifications?.cancel()

        runtime.notifications = viewModelScope.launch {
            ModelTask.quiet {
                storage.notificationPlanUpdates(today = day).collect { plan ->
                    withContext(Dispatchers.IO) {
                        scheduler.apply(
                            plan,
                            now = dependencies.clock.now,
                        )
                    }
                }
            }
        }
    }

    private suspend fun generateRecurring(storage: AppStorage) {
        ModelTask.quiet {
            storage.generateRecurringEntries(
                through = input.today,
                at = dependencies.clock.now,
            )
        }
    }

    companion object {
        fun deviceDay(): LocalDate = LocalDate.of(
            instant = ScreenClock.system.now,
            timeZone = ZoneId.systemDefault(),
        )
    }
}
