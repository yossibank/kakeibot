import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension WidgetGuideStage {
    var calendarSmall: some View {
        HStack(spacing: Spacing.xl) {
            VStack(spacing: Spacing.xs) {
                calendarHeader(size: .callout, amountSize: .footnote)

                calendarGrid(showsAmount: false)
            }
            .padding(Spacing.l)
            .frame(width: Self.widgetHeight, height: Self.widgetHeight)
            .card(cornerRadius: Self.widgetRadius)

            appGrid
        }
    }

    var calendarMedium: some View {
        HStack(spacing: Spacing.l) {
            calendarGrid(showsAmount: false)
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 0) {
                calendarTotal("今日の支出", amount: FeatureArtSample.todayExpense, size: .title2)

                Spacer(minLength: 0)

                calendarTotal("11月の支出", amount: FeatureArtSample.monthExpense, size: .callout)

                Spacer(minLength: 0)

                calendarTotal("今月あといくら", amount: FeatureArtSample.remaining, size: .callout)
            }
            .frame(width: 112, alignment: .leading)
        }
        .padding(Spacing.l)
        .frame(height: Self.widgetHeight)
        .card(cornerRadius: Self.widgetRadius)
    }

    var calendarLarge: some View {
        VStack(spacing: Spacing.xs) {
            calendarHeader(size: .title3, amountSize: .title3)

            calendarGrid(showsAmount: true)
        }
        .padding(Spacing.l)
        .frame(height: Self.largeHeight)
        .card(cornerRadius: Self.widgetRadius)
    }
}

private extension WidgetGuideStage {
    func calendarHeader(
        size: FontSize,
        amountSize: FontSize
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            Text("11月")
                .displayFont(size, weight: .semibold)
                .foregroundStyle(Palette.text)
                .fixedSize()

            Spacer(minLength: 0)

            AmountText(
                FeatureArtSample.monthExpense,
                font: .size(amountSize, weight: .semibold),
                color: Palette.accentStrong
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
    }

    func calendarTotal(
        _ title: String,
        amount: Int,
        size: FontSize
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)

            AmountText(
                amount,
                font: .size(size, weight: .semibold),
                color: Palette.accentStrong
            )
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
    }

    func calendarGrid(showsAmount: Bool) -> some View {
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

            ForEach(0..<Self.calendarWeeks, id: \.self) { week in
                HStack(spacing: Spacing.xxs) {
                    ForEach(1...7, id: \.self) { weekday in
                        calendarCell(week * 7 + weekday, showsAmount: showsAmount)
                    }
                }
            }
        }
    }

    @ViewBuilder
    func calendarCell(
        _ day: Int,
        showsAmount: Bool
    ) -> some View {
        let date = Self.calendarMonth.flatMap { LocalDate(yearMonth: $0, day: day) }
        let today = Self.dayExpenses.count
        let expense = day <= today ? Self.dayExpenses[day - 1] : 0
        let heat = DayHeat.ratio(of: expense, peak: Self.dayExpenses.max() ?? 0)
        let radius = corner.radius(showsAmount ? Radius.s : Radius.xs)
        let shape = RoundedRectangle(cornerRadius: radius)

        if let date {
            VStack(spacing: 0) {
                Text(String(day))
                    .displayFont(showsAmount ? .footnote : .caption2)
                    .foregroundStyle(date.tint ?? Palette.text)

                if showsAmount, expense > 0 {
                    AmountText(
                        expense,
                        type: .expense,
                        font: .size(.caption2),
                        isCompact: true
                    )
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .opacity(day > today ? 0.45 : 1)
            .padding(.horizontal, 1)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(DayHeat.color(heat), in: shape)
            .overlay {
                if day == today {
                    shape.strokeBorder(Palette.accent, lineWidth: 1)
                }
            }
        } else {
            Color.clear
        }
    }
}

private extension WidgetGuideStage {
    static let calendarMonth = YearMonth("2026-11")
    static let calendarWeeks = 5

    static let dayExpenses = [
        3200, 1850, 980, 0, 4200, 12800, 16400,
        19800, 1100, 38000, 2600, 0, 5400, 43090,
        2400, 0, 3200, 1600, FeatureArtSample.todayExpense
    ]
}
