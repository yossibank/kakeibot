import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension WidgetGuideStage {
    var budget: some View {
        HStack(spacing: Spacing.l) {
            budgetRest

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text("今日の支出")
                        .textFont(size: .caption)
                        .foregroundStyle(Palette.subtext)

                    Spacer(minLength: 4)

                    Text("あと 12 日")
                        .textFont(size: .micro)
                        .foregroundStyle(Palette.subtext)
                }

                AmountText(
                    FeatureArtSample.todayExpense,
                    font: .size(.title, weight: .bold),
                    color: Palette.accentStrong
                )

                Rectangle()
                    .fill(Palette.line)
                    .frame(height: 1)
                    .padding(.vertical, Spacing.s)

                VStack(spacing: Spacing.xs) {
                    row("今週の支出", amount: FeatureArtSample.weekExpense)
                    row("今月の支出", amount: FeatureArtSample.monthExpense)
                    row("家賃 11/27", amount: 85000)
                }

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(Spacing.l)
        .frame(height: Self.widgetHeight)
        .card(cornerRadius: Self.widgetRadius)
    }

    var budgetSmall: some View {
        HStack(spacing: Spacing.xl) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text("今月あといくら")
                        .textFont(size: .caption)
                        .tracking(1)
                        .foregroundStyle(Palette.accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)

                    Spacer(minLength: 4)

                    Text("あと 12 日")
                        .textFont(size: .micro)
                        .foregroundStyle(Palette.subtext)
                        .fixedSize()
                }

                Spacer(minLength: 4)

                remainingDial

                Spacer(minLength: 4)

                HStack(alignment: .firstTextBaseline) {
                    Text("今日の支出")
                        .textFont(size: .caption)
                        .foregroundStyle(Palette.subtext)

                    Spacer(minLength: 4)

                    AmountText(
                        FeatureArtSample.todayExpense,
                        font: .size(.small, weight: .semibold),
                        color: Palette.text
                    )
                }
            }
            .padding(Spacing.m)
            .frame(width: Self.widgetHeight, height: Self.widgetHeight)
            .card(cornerRadius: Self.widgetRadius)

            Grid(horizontalSpacing: 22, verticalSpacing: 22) {
                GridRow {
                    app(Self.apps[0])
                    app(Self.apps[1])
                }

                GridRow {
                    app(Self.apps[2])
                    app(Self.apps[3])
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    var budgetRest: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("今月あといくら")
                .textFont(size: .caption)
                .tracking(1)
                .foregroundStyle(Palette.accent)

            Spacer(minLength: 4)

            remainingDial

            Spacer(minLength: 4)

            Text("予算 \(Yen.text(200_000))")
                .textFont(size: .caption)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
    }

    var remainingDial: some View {
        ZStack(alignment: .bottom) {
            HalfDial(progress: 0.62, scale: .compact)

            AmountText(
                FeatureArtSample.remaining,
                font: .size(.headline, weight: .bold),
                color: Palette.accentStrong
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.horizontal, Spacing.xl)
        }
    }
}
