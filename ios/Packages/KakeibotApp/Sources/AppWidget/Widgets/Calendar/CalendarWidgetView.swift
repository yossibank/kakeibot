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
        let month = "\(summary.title)の支出"

        let spent: [AmountColumn.Item] = [
            .init("今日の支出", amount: Yen.text(summary.todayExpense)),
            .init(month, amount: Yen.text(summary.monthExpense))
        ]

        let left = summary.usage.map { usage in
            AmountColumn.Item(
                usage.remainingTitle,
                amount: usage.remainingAmountText,
                color: usage.amountTint
            )
        }

        return AmountColumn(spent + [left].compactMap(\.self))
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
