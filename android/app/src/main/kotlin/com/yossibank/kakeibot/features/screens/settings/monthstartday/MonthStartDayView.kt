package com.yossibank.kakeibot.features.screens.settings.monthstartday

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.core.concepts.date.HolidayShift
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.date.MonthStartDay
import com.yossibank.kakeibot.designsystem.components.surface.card
import com.yossibank.kakeibot.designsystem.theme.FontSize
import com.yossibank.kakeibot.designsystem.theme.FontTextStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.displayFont
import com.yossibank.kakeibot.designsystem.theme.textFont
import com.yossibank.kakeibot.featuremodels.shared.period.PeriodText
import com.yossibank.kakeibot.featuremodels.shared.period.keepingShift
import com.yossibank.kakeibot.featuremodels.shared.period.title
import com.yossibank.kakeibot.features.shared.settingsparts.input.ChoiceChip

val MonthStartDay.title: String
    get() = PeriodText.startDay(this)

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun MonthStartDayView(
    selection: MonthStartDay,
    today: LocalDate,
    onSelect: (MonthStartDay) -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier.verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(Spacing.l),
    ) {
        PeriodCard(
            selection = selection,
            today = today,
        )

        Column(
            modifier = Modifier
                .fillMaxWidth()
                .card()
                .padding(Spacing.l),
            verticalArrangement = Arrangement.spacedBy(Spacing.m),
        ) {
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(Spacing.s),
                verticalArrangement = Arrangement.spacedBy(Spacing.s),
            ) {
                MonthStartDay.allDays.forEach { day ->
                    ChoiceChip(
                        title = if (day.isLastDay) "末日" else "${day.day}",
                        isSelected = day.day == selection.day,
                        onSelect = { onSelect(day.keepingShift(of = selection)) },
                        modifier = Modifier.widthIn(min = 40.dp),
                    )
                }
            }
        }

        ShiftSection(
            selection = selection,
            today = today,
            onSelect = { onSelect(selection.shifted(by = it)) },
        )
    }
}

@Composable
private fun PeriodCard(
    selection: MonthStartDay,
    today: LocalDate,
) {
    val month = today.periodMonth(startingOn = selection)

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .card()
            .padding(vertical = Spacing.xl),
        verticalArrangement = Arrangement.spacedBy(Spacing.s),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(
            text = "いまの期間",
            color = Palette.accent,
            style = textFont(style = FontTextStyle.caption2),
        )

        Text(
            text = PeriodText.current(
                startingOn = selection,
                today = today,
            ),
            color = Palette.accentStrong,
            style = displayFont(size = FontSize.title),
        )

        Text(
            text = "${month.month}月として数えます",
            color = Palette.subtext,
            style = textFont(style = FontTextStyle.caption),
        )
    }
}

@Composable
private fun ShiftSection(
    selection: MonthStartDay,
    today: LocalDate,
    onSelect: (HolidayShift) -> Unit,
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .card()
            .padding(Spacing.l),
        verticalArrangement = Arrangement.spacedBy(Spacing.m),
    ) {
        Text(
            text = "土日・祝日のとき",
            color = Palette.accent,
            style = textFont(style = FontTextStyle.caption2),
        )

        Row(horizontalArrangement = Arrangement.spacedBy(Spacing.s)) {
            HolidayShift.entries.forEach { shift ->
                ChoiceChip(
                    title = shift.title,
                    isSelected = selection.shift == shift,
                    onSelect = { onSelect(shift) },
                )
            }
        }

        Text(
            text = PeriodText.shiftNote(
                startingOn = selection,
                today = today,
            ),
            color = Palette.subtext,
            style = textFont(style = FontTextStyle.caption),
        )
    }
}
