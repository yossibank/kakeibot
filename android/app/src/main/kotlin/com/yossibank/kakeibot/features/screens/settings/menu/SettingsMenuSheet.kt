package com.yossibank.kakeibot.features.screens.settings.menu

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.R
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.date.Weekday
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.designsystem.components.notice.NoticeBanner
import com.yossibank.kakeibot.designsystem.components.surface.card
import com.yossibank.kakeibot.designsystem.theme.FontTextStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.screens.settings.menu.SettingsMenuModel
import com.yossibank.kakeibot.featuremodels.screens.settings.menu.SettingsMenuModel.Screen
import com.yossibank.kakeibot.featuremodels.shared.datechoice.shortName
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.model.perform
import com.yossibank.kakeibot.features.screens.settings.budgets.BudgetListView
import com.yossibank.kakeibot.features.screens.settings.monthstartday.MonthStartDayView
import com.yossibank.kakeibot.features.screens.settings.monthstartday.title
import com.yossibank.kakeibot.features.screens.settings.recurring.RecurringListView
import com.yossibank.kakeibot.features.shared.settingsparts.hint.SettingsHintButton
import com.yossibank.kakeibot.features.shared.settingsparts.hint.SettingsIntroCard
import com.yossibank.kakeibot.features.shared.settingsparts.hint.SettingsIntroNote
import com.yossibank.kakeibot.features.shared.settingsparts.input.ChoiceChip
import com.yossibank.kakeibot.features.shared.settingsparts.input.SettingsRow
import com.yossibank.kakeibot.features.shared.settingsparts.layout.SettingsDivider
import com.yossibank.kakeibot.features.shared.settingsparts.layout.SettingsFrame
import com.yossibank.kakeibot.features.shared.settingsparts.layout.SettingsNote

@Composable
fun SettingsMenuSheet(
    parts: ScreenParts,
    today: LocalDate,
    onClose: () -> Unit,
    openRecurring: Identifier<Recurring>? = null,
) {
    val model = remember(parts) {
        SettingsMenuModel(
            parts = parts,
            screen = if (openRecurring != null) Screen.recurrings else Screen.menu,
        )
    }

    val screen = model.state.screen

    LaunchedEffect(model) {
        model.observe()
    }

    fun back() {
        when (screen) {
            Screen.menu -> onClose()
            else -> model.state.open(Screen.menu)
        }
    }

    BackHandler(onBack = ::back)

    SettingsMenuFrame(
        model = model,
        screen = screen,
        today = today,
        onBack = ::back,
    )

    if (screen == Screen.budgets) {
        BudgetListView(
            parts = parts,
            today = today,
            onBack = ::back,
        )
    }

    if (screen == Screen.recurrings) {
        RecurringListView(
            parts = parts,
            today = today,
            onBack = ::back,
            opening = openRecurring,
        )
    }
}

val Weekday.title: String
    get() = "${shortName}曜日"

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun SettingsMenuWeekStart(
    selection: Weekday,
    onSelect: (Weekday) -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .card()
            .padding(Spacing.l),
        verticalArrangement = Arrangement.spacedBy(Spacing.m),
    ) {
        Text(
            text = "カレンダーの左端の曜日と、振り返りの 1 週間の区切りに使います。",
            color = Palette.subtext,
            style = textFont(style = FontTextStyle.footnote),
        )

        FlowRow(
            horizontalArrangement = Arrangement.spacedBy(Spacing.s),
            verticalArrangement = Arrangement.spacedBy(Spacing.s),
        ) {
            Weekday.week(startingOn = Weekday.sunday).forEach { weekday ->
                ChoiceChip(
                    title = weekday.title,
                    isSelected = weekday == selection,
                    onSelect = { onSelect(weekday) },
                )
            }
        }
    }
}

@Composable
private fun SettingsMenuFrame(
    model: SettingsMenuModel,
    screen: Screen,
    today: LocalDate,
    onBack: () -> Unit,
) {
    SettingsFrame(
        title = screen.title,
        isRoot = screen == Screen.menu,
        onBack = onBack,
        followsKeyboard = true,
        trailing = {
            if (screen == Screen.monthStart) {
                SettingsHintButton(
                    fold = model.input.monthStartHint,
                    model = model,
                )
            }
        },
    ) {
        if (model.state.notices.error.message.isNotEmpty()) {
            NoticeBanner(
                message = model.state.notices.error.message,
                onClose = model.state.notices.error::clear,
            )
        }

        SettingsMenuPage(
            model = model,
            screen = screen,
            today = today,
        )
    }
}

@Composable
private fun SettingsMenuPage(
    model: SettingsMenuModel,
    screen: Screen,
    today: LocalDate,
) {
    when (screen) {
        Screen.menu -> {
            SettingsMenuList(model = model)
        }

        Screen.monthStart -> {
            SettingsIntroCard(
                icon = R.drawable.ic_calendar,
                headline = "給料日に合わせて" to "1 か月を数えられます",
                fold = model.input.monthStartHint,
                model = model,
                notes = listOf(
                    SettingsIntroNote(R.drawable.ic_chevron_right, "給料日から、次の給料日の前日までです"),
                    SettingsIntroNote(R.drawable.ic_calendar, "29〜31 日が無い月は、月末からです"),
                    SettingsIntroNote(R.drawable.ic_swap, "土日・祝日は、平日にずらせます"),
                ),
            )

            MonthStartDayView(
                selection = model.input.monthStartDay,
                today = today,
                onSelect = { day -> model.perform { it.choose(monthStartDay = day) } },
            )
        }

        Screen.weekStart -> {
            SettingsMenuWeekStart(
                selection = model.input.weekStart,
                onSelect = { weekday -> model.perform { it.choose(weekStart = weekday) } },
            )
        }

        Screen.budgets, Screen.recurrings -> {}
    }
}

@Composable
private fun SettingsMenuList(model: SettingsMenuModel) {
    SettingsNote(text = "予算と期間")

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .card(),
    ) {
        SettingsRow(
            title = "予算",
            value = "",
            onSelect = { model.state.open(Screen.budgets) },
        )

        SettingsDivider()

        SettingsRow(
            title = "固定費",
            value = "${model.input.recurringCount} 件",
            onSelect = { model.state.open(Screen.recurrings) },
        )

        SettingsDivider()

        SettingsRow(
            title = "月の始まり",
            value = model.input.monthStartDay.title,
            onSelect = { model.state.open(Screen.monthStart) },
        )

        SettingsDivider()

        SettingsRow(
            title = "週の始まり",
            value = model.input.weekStart.title,
            onSelect = { model.state.open(Screen.weekStart) },
        )
    }
}
