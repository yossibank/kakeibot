import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension HomeView {
    var weekCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardHeader("今週の支出", note: Yen.text(model.output.weekTotal)) {
                HomeCardLink {
                    onAction(.showReview)
                }
            }

            HStack(alignment: .bottom, spacing: Spacing.s) {
                ForEach(model.output.weekDays) { day in
                    weekBar(day)
                }
            }
            .padding(.vertical, Spacing.s)
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.s)
        .card()
    }
}

private extension HomeView {
    func weekBar(_ day: HomeWeekDay) -> some View {
        let ratio = weekPeak > 0 ? Double(day.amount) / Double(weekPeak) : 0
        let height = max(Self.weekBarHeight * ratio, 3)
        let fill = day.isToday ? Palette.accent : Palette.accent.opacity(.muted)
        let barColor = day.isAhead ? Palette.line.opacity(.medium) : fill

        return VStack(spacing: Spacing.xs) {
            Text(day.amount > 0 ? Yen.shortText(day.amount) : " ")
                .textFont(.caption2)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            RoundedRectangle(cornerRadius: Radius.xs)
                .fill(barColor)
                .frame(height: height)
                .frame(height: Self.weekBarHeight, alignment: .bottom)

            Text(day.label)
                .textFont(.caption2, weight: day.isToday ? .bold : nil)
                .foregroundStyle(day.isToday ? Palette.accent : Palette.subtext)
        }
        .frame(maxWidth: .infinity, alignment: .bottom)
    }
}

private extension HomeView {
    static let weekBarHeight: CGFloat = 72

    var weekPeak: Int {
        model.output.weekDays.map(\.amount).max() ?? 0
    }
}
