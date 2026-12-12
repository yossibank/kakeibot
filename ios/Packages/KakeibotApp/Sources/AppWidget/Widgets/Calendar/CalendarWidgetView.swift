import Core
import DesignSystem
import SwiftUI
import WidgetKit

struct CalendarWidgetView: View {
    @Environment(\.widgetFamily) private var family

    let entry: CalendarWidgetEntry

    var body: some View {
        content
            .padding(Spacing.l)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .widgetURL(route.url)
            .widgetTheme(entry.look, style: entry.style)
    }
}

private extension CalendarWidgetView {
    @ViewBuilder
    var content: some View {
        if let summary = entry.summary {
            if isLocked {
                calendar(summary)
                    .blur(radius: 6)
                    .overlay {
                        offer
                    }
            } else {
                calendar(summary)
            }
        } else {
            Text("アプリを開くと出ます")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
                .multilineTextAlignment(.center)
        }
    }

    var offer: some View {
        VStack(spacing: Spacing.s) {
            Text("この大きさは Pro で使えます")
                .textFont(.footnote, weight: .semibold)
                .foregroundStyle(Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            Text("Pro を見る")
                .textFont(.footnote, weight: .bold)
                .padding(.horizontal, Spacing.l)
                .frame(height: 36)
                .goldBackground()
        }
    }

    @ViewBuilder
    func calendar(_ summary: CalendarWidgetSummary) -> some View {
        switch family {
        case .systemMedium:
            HStack(spacing: Spacing.l) {
                CalendarWidgetGrid(summary: summary, showsAmount: false)
                    .frame(maxWidth: .infinity)

                totals(summary)
                    .frame(width: 112)
            }

        default:
            VStack(spacing: Spacing.xs) {
                header(summary)

                CalendarWidgetGrid(summary: summary, showsAmount: family == .systemLarge)
            }
        }
    }

    func header(_ summary: CalendarWidgetSummary) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            Text(summary.title)
                .displayFont(family == .systemLarge ? .title3 : .callout, weight: .semibold)
                .foregroundStyle(Palette.text)
                .fixedSize()

            Spacer(minLength: 0)

            AmountText(
                summary.monthExpense,
                font: .size(family == .systemLarge ? .title3 : .footnote, weight: .semibold),
                color: Palette.accentStrong
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .privacySensitive()
        }
    }

    func totals(_ summary: CalendarWidgetSummary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            total("今日の支出", amount: summary.todayExpense, size: .title2)

            Spacer(minLength: 0)

            total("\(summary.title)の支出", amount: summary.monthExpense, size: .callout)

            if let usage = summary.usage {
                Spacer(minLength: 0)

                VStack(alignment: .leading, spacing: 0) {
                    caption(usage.remainingTitle)

                    Text(usage.remainingAmountText)
                        .displayFont(.callout, weight: .semibold)
                        .monospacedDigit()
                        .foregroundStyle(usage.amountTint)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .privacySensitive()
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    func total(
        _ title: String,
        amount: Int,
        size: FontSize
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            caption(title)

            AmountText(
                amount,
                font: .size(size, weight: .semibold),
                color: Palette.accentStrong
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .privacySensitive()
        }
    }

    func caption(_ text: String) -> some View {
        Text(text)
            .textFont(.caption2)
            .foregroundStyle(Palette.subtext)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
}

private extension CalendarWidgetView {
    var isLocked: Bool {
        family != .systemSmall && !entry.isUnlocked
    }

    var route: PlannedNotification.Route {
        isLocked && entry.summary != nil
            ? .pro
            : .home
    }
}
