import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension WidgetGuideStage {
    var calendarSmall: some View {
        HStack(spacing: Spacing.xl) {
            VStack(spacing: Spacing.xs) {
                calendarHeader(size: .callout, amountSize: .footnote)

                FeatureArtCalendar(showsAmount: false)
            }
            .padding(Spacing.l)
            .frame(width: Self.widgetHeight, height: Self.widgetHeight)
            .card(cornerRadius: Self.widgetRadius)

            appGrid
        }
    }

    var calendarMedium: some View {
        HStack(spacing: Spacing.l) {
            FeatureArtCalendar(showsAmount: false)
                .frame(maxWidth: .infinity)

            AmountColumn(
                .init("今日の支出", amount: Yen.text(FeatureArtSample.todayExpense)),
                .init("11月の支出", amount: Yen.text(FeatureArtSample.monthExpense)),
                .init("今月あといくら", amount: Yen.text(FeatureArtSample.remaining))
            )
            .frame(width: 112)
        }
        .padding(Spacing.l)
        .frame(height: Self.widgetHeight)
        .card(cornerRadius: Self.widgetRadius)
    }

    var calendarLarge: some View {
        VStack(spacing: Spacing.xs) {
            calendarHeader(size: .title3, amountSize: .title3)

            FeatureArtCalendar(showsAmount: true)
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
}
