import Core
import DesignSystem
import SwiftUI

struct CalendarWidgetGrid: View {
    let summary: CalendarWidgetSummary
    let showsAmount: Bool

    var body: some View {
        VStack(spacing: Spacing.xxs) {
            HStack(spacing: Spacing.xxs) {
                ForEach(summary.weekdays, id: \.self) { weekday in
                    Text(weekday.shortName)
                        .textFont(.caption2)
                        .foregroundStyle(weekday.tint ?? Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity)
                }
            }

            ForEach(Array(summary.weeks.enumerated()), id: \.offset) { _, week in
                HStack(spacing: Spacing.xxs) {
                    ForEach(Array(week.enumerated()), id: \.offset) { _, date in
                        if let date {
                            HeatDayTile(
                                date,
                                today: summary.today,
                                expense: summary.expense(on: date),
                                peak: summary.peak,
                                showsAmount: showsAmount
                            )
                        } else {
                            Color.clear
                        }
                    }
                }
            }
        }
    }
}
