import Core
import DesignSystem
import SwiftUI
import WidgetKit

struct BudgetWidgetView: View {
    @Environment(\.widgetFamily) private var family

    let entry: BudgetWidgetEntry

    var body: some View {
        content
            .padding(Spacing.l)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .widgetURL(PlannedNotification.Route.home.url)
            .widgetTheme(entry.look, style: entry.style)
    }
}

private extension BudgetWidgetView {
    struct Row {
        let title: String
        let amount: Int
    }
}

private extension BudgetWidgetView {
    @ViewBuilder
    var content: some View {
        if let summary = entry.summary {
            switch family {
            case .systemMedium:
                medium(summary)

            default:
                small(summary)
            }
        } else {
            Text("アプリを開くと出ます")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
                .multilineTextAlignment(.center)
        }
    }

    func small(_ summary: BudgetWidgetSummary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                title(of: summary)

                Spacer(minLength: 4)

                days(of: summary)
            }

            Spacer(minLength: 4)

            dial(summary)

            Spacer(minLength: 4)

            footer(of: summary)
        }
    }

    func medium(_ summary: BudgetWidgetSummary) -> some View {
        HStack(spacing: Spacing.xl) {
            budgetColumn(of: summary)
                .frame(maxWidth: .infinity)

            spendingColumn(of: summary)
                .frame(maxWidth: .infinity)
        }
    }

    func budgetColumn(of summary: BudgetWidgetSummary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            title(of: summary)

            Spacer(minLength: 4)

            dial(summary)

            Spacer(minLength: 4)

            Text(budgetNote(of: summary))
                .textFont(size: .caption)
                .monospacedDigit()
                .foregroundStyle(noteColor(of: summary))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity)
                .privacySensitive()
        }
    }

    func spendingColumn(of summary: BudgetWidgetSummary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("今日の支出")
                    .textFont(size: .caption)
                    .foregroundStyle(Palette.subtext)

                Spacer(minLength: 4)

                days(of: summary)
            }

            AmountText(
                summary.todayExpense,
                font: .size(.title, weight: .bold),
                color: Palette.accentStrong
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .privacySensitive()

            Rectangle()
                .fill(Palette.line)
                .frame(height: 1)
                .padding(.vertical, Spacing.s)

            VStack(spacing: Spacing.s) {
                ForEach(rows(of: summary)) { row in
                    HStack(alignment: .firstTextBaseline) {
                        Text(row.title)
                            .textFont(size: .caption)
                            .foregroundStyle(Palette.subtext)

                        Spacer(minLength: 8)

                        AmountText(
                            row.amount,
                            font: .size(.body, weight: .medium),
                            color: Palette.text
                        )
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .privacySensitive()
                    }
                }
            }

            Spacer(minLength: 0)
        }
    }

    func title(of summary: BudgetWidgetSummary) -> some View {
        Text(titleText(of: summary))
            .textFont(size: .caption)
            .tracking(1)
            .foregroundStyle(Palette.accent)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }

    @ViewBuilder
    func days(of summary: BudgetWidgetSummary) -> some View {
        if let usage = summary.usage {
            Text("あと \(usage.daysLeft) 日")
                .textFont(size: .micro)
                .foregroundStyle(Palette.subtext)
        }
    }

    func dial(_ summary: BudgetWidgetSummary) -> some View {
        let usage = summary.usage

        return ZStack(alignment: .bottom) {
            HalfDial(
                progress: usage?.progress,
                tint: usage?.tint ?? Palette.accent,
                scale: .compact
            )

            Text(amount(of: summary))
                .displayFont(.title, weight: .bold)
                .monospacedDigit()
                .foregroundStyle(amountColor(of: summary))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, 28)
                .privacySensitive()
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    func footer(of summary: BudgetWidgetSummary) -> some View {
        if let warning = summary.usage?.warningText {
            Text(warning)
                .textFont(size: .caption, weight: .semibold)
                .foregroundStyle(noteColor(of: summary))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity)
        } else {
            HStack(alignment: .firstTextBaseline) {
                Text("今日の支出")
                    .textFont(size: .caption)
                    .foregroundStyle(Palette.subtext)

                Spacer(minLength: 4)

                AmountText(
                    summary.todayExpense,
                    font: .size(.small, weight: .semibold),
                    color: Palette.text
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .privacySensitive()
            }
        }
    }
}

private extension BudgetWidgetView {
    func titleText(of summary: BudgetWidgetSummary) -> String {
        summary.usage?.remainingTitle ?? "今月の支出"
    }

    func amount(of summary: BudgetWidgetSummary) -> String {
        guard let usage = summary.usage else {
            return Yen.text(summary.monthExpense)
        }

        return usage.remainingAmountText
    }

    func amountColor(of summary: BudgetWidgetSummary) -> Color {
        summary.usage?.amountTint ?? Palette.accentStrong
    }

    func budgetNote(of summary: BudgetWidgetSummary) -> String {
        guard let usage = summary.usage else {
            return "予算は決めていません"
        }

        return usage.warningText ?? usage.budgetText
    }

    func noteColor(of summary: BudgetWidgetSummary) -> Color {
        guard
            let usage = summary.usage,
            usage.warningText != nil
        else {
            return Palette.subtext
        }

        return usage.tint
    }

    func rows(of summary: BudgetWidgetSummary) -> [Row] {
        let week = Row(title: "今週の支出", amount: summary.weekExpense)

        let spending = summary.usage == nil
            ? [Row(title: "昨日の支出", amount: summary.yesterdayExpense), week]
            : [week, Row(title: "今月の支出", amount: summary.monthExpense)]

        guard let next = summary.nextRecurring else {
            return spending
        }

        let title = "\(next.title) \(next.date.monthDayText)"

        return spending + [Row(title: title, amount: next.amount)]
    }
}

extension BudgetWidgetView.Row: Identifiable {
    var id: String {
        title
    }
}
