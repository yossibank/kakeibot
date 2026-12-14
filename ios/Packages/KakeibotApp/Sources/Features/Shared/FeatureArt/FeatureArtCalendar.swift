import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct FeatureArtCalendar: View {
    let showsAmount: Bool

    var body: some View {
        VStack(spacing: Spacing.xxs) {
            HStack(spacing: Spacing.xxs) {
                ForEach(Weekday.week(startingOn: .sunday), id: \.self) { weekday in
                    Text(weekday.shortName)
                        .textFont(.caption2)
                        .foregroundStyle(weekday.tint ?? Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity)
                }
            }

            ForEach(0..<Self.weeks, id: \.self) { week in
                HStack(spacing: Spacing.xxs) {
                    ForEach(1...7, id: \.self) { weekday in
                        cell(week * 7 + weekday)
                    }
                }
            }
        }
    }
}

private extension FeatureArtCalendar {
    @ViewBuilder
    func cell(_ day: Int) -> some View {
        let today = Self.dayExpenses.count

        if
            let date = Self.month.flatMap({ LocalDate(yearMonth: $0, day: day) }),
            let todayDate = Self.month.flatMap({ LocalDate(yearMonth: $0, day: today) }) {
            HeatDayTile(
                date,
                today: todayDate,
                expense: day <= today ? Self.dayExpenses[day - 1] : 0,
                peak: Self.dayExpenses.max() ?? 0,
                showsAmount: showsAmount
            )
        } else {
            Color.clear
        }
    }
}

private extension FeatureArtCalendar {
    static let month = YearMonth("2026-11")
    static let weeks = 5

    static let dayExpenses = [
        3200, 1850, 980, 0, 4200, 12800, 16400,
        19800, 1100, 38000, 2600, 0, 5400, 43090,
        2400, 0, 3200, 1600, FeatureArtSample.todayExpense
    ]
}
