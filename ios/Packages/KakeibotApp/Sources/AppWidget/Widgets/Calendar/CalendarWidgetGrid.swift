import Core
import DesignSystem
import SwiftUI

struct CalendarWidgetGrid: View {
    @Environment(\.themeStyle.corner) private var corner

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
                            cell(date)
                        } else {
                            Color.clear
                        }
                    }
                }
            }
        }
    }
}

private extension CalendarWidgetGrid {
    func cell(_ date: LocalDate) -> some View {
        let expense = summary.expense(on: date)
        let heat = DayHeat.ratio(of: expense, peak: summary.peak)
        let shape = RoundedRectangle(cornerRadius: corner.radius(radius))

        return VStack(spacing: 0) {
            Text(String(date.day))
                .displayFont(showsAmount ? .footnote : .caption2)
                .foregroundStyle(date.tint ?? Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            if showsAmount, expense > 0 {
                AmountText(
                    expense,
                    type: .expense,
                    font: .size(.caption2),
                    isCompact: true
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .privacySensitive()
            }
        }
        .opacity(date > summary.today ? 0.45 : 1)
        .padding(.horizontal, 1)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DayHeat.color(heat), in: shape)
        .overlay {
            if date == summary.today {
                shape.strokeBorder(Palette.accent, lineWidth: 1)
            }
        }
    }
}

private extension CalendarWidgetGrid {
    var radius: CGFloat {
        showsAmount ? Radius.s : Radius.xs
    }
}
