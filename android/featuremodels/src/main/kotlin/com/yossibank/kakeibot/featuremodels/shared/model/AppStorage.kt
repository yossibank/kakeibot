package com.yossibank.kakeibot.featuremodels.shared.model

import android.content.Context
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.notification.PlannedNotification
import com.yossibank.kakeibot.core.concepts.theme.ThemeLook
import com.yossibank.kakeibot.core.concepts.theme.ThemeStyle
import com.yossibank.kakeibot.store.database.AppDatabase
import com.yossibank.kakeibot.store.database.file
import com.yossibank.kakeibot.store.queries.methods.notificationInput
import com.yossibank.kakeibot.store.queries.methods.notificationInputUpdates
import com.yossibank.kakeibot.store.queries.methods.style
import com.yossibank.kakeibot.store.queries.methods.styleUpdates
import com.yossibank.kakeibot.store.queries.methods.themeLook
import com.yossibank.kakeibot.store.queries.methods.themeLookUpdates
import com.yossibank.kakeibot.store.writes.methods.generateRecurringEntries
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import java.time.Instant

class AppStorage private constructor(
    private val database: AppDatabase,
) {
    fun parts(clock: ScreenClock): ScreenParts = ScreenParts(
        database = database,
        clock = clock,
    )

    suspend fun themeLook(): ThemeLook = database.themeLook()

    suspend fun style(): ThemeStyle = database.style()

    fun themeLookUpdates(): Flow<ThemeLook> = database.themeLookUpdates()

    fun styleUpdates(): Flow<ThemeStyle> = database.styleUpdates()

    suspend fun notificationPlan(today: LocalDate): List<PlannedNotification> =
        database.notificationInput(from = today).plan(today = today)

    fun notificationPlanUpdates(today: LocalDate): Flow<List<PlannedNotification>> =
        database.notificationInputUpdates(from = today).map { it.plan(today = today) }

    suspend fun generateRecurringEntries(
        through: LocalDate,
        at: Instant,
    ) {
        database.generateRecurringEntries(
            through = through,
            at = at,
        )
    }

    fun close() {
        database.close()
    }

    companion object {
        suspend fun file(
            context: Context,
            now: Instant,
        ): AppStorage = AppStorage(database = AppDatabase.file(context, now = now))
    }
}
