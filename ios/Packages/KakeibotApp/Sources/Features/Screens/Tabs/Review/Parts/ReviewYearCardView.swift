import DesignSystem
import FeatureModels
import SwiftUI

struct ReviewYearCardView: View {
    let card: ReviewYearSummary
    let rowHeight: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            heading

            ReviewYearPattern(card: card, rowHeight: rowHeight)

            stats
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private extension ReviewYearCardView {
    var heading: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            HStack(spacing: Spacing.s) {
                Text(card.title)

                if let note = card.note {
                    Text(note)
                }
            }
            .textFont(.caption)
            .foregroundStyle(Palette.subtext)

            HStack(alignment: .lastTextBaseline, spacing: Spacing.s) {
                Text("\(card.recordedDays) 日")
                    .displayFont(.display, weight: .bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Palette.accent, Palette.accentStrong],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)

                Text("記録しました")
                    .textFont(.footnote)
                    .foregroundStyle(Palette.text)
                    .minimumScaleFactor(0.8)
            }
            .lineLimit(1)
        }
    }

    var stats: some View {
        HStack(spacing: 0) {
            stat("いちばん続いた", value: card.longest, unit: "日")

            divider

            stat("記録の件数", value: card.entryCount, unit: "件")

            divider

            stat("支出なしの日", value: card.noSpendDays, unit: "日")

            if let withinBudget = card.withinBudget {
                divider

                stat("予算内の月", value: withinBudget, unit: "か月")
            }
        }
        .padding(.vertical, Spacing.s)
        .background(Palette.accent.opacity(.faint), in: .rect(cornerRadius: Radius.m))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.m)
                .strokeBorder(Palette.accent.opacity(.muted), lineWidth: 0.75)
        }
    }

    var divider: some View {
        Rectangle()
            .fill(Palette.accent.opacity(.soft))
            .frame(width: 0.75, height: 26)
    }

    func stat(
        _ title: String,
        value: Int,
        unit: String
    ) -> some View {
        VStack(spacing: Spacing.xxs) {
            HStack(alignment: .lastTextBaseline, spacing: 1) {
                Text(value.formatted())
                    .displayFont(.body, weight: .bold)
                    .foregroundStyle(Palette.accentStrong)
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)

                Text(unit)
                    .textFont(.caption2)
                    .foregroundStyle(Palette.text)
                    .minimumScaleFactor(0.8)
            }

            Text(title)
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)
                .minimumScaleFactor(0.5)
        }
        .lineLimit(1)
        .padding(.horizontal, Spacing.xs)
        .frame(maxWidth: .infinity)
    }
}
