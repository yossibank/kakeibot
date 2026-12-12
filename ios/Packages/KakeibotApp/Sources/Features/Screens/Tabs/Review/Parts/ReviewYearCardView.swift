import DesignSystem
import FeatureModels
import SwiftUI

struct ReviewYearCardView: View {
    let card: ReviewYearSummary

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            heading

            pattern

            Spacer(minLength: 0)

            stats

            Text("かけいぼっと")
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private extension ReviewYearCardView {
    var heading: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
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
                    .foregroundStyle(Palette.gold)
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

    var pattern: some View {
        Canvas { context, size in
            let step = size.width / CGFloat(card.columns)
            let side = step - Self.gap

            for (row, month) in card.months.enumerated() {
                for (column, day) in month.days.enumerated() {
                    let origin = CGPoint(x: CGFloat(column) * step, y: CGFloat(row) * step)
                    let rect = CGRect(origin: origin, size: CGSize(width: side, height: side))
                    Self.draw(day, in: rect, with: context)
                }
            }
        }
        .aspectRatio(
            CGFloat(card.columns) / CGFloat(max(card.months.count, 1)),
            contentMode: .fit
        )
    }

    var stats: some View {
        Grid(alignment: .leading, horizontalSpacing: Spacing.l, verticalSpacing: Spacing.m) {
            GridRow {
                stat("いちばん続いた", value: "\(card.longest) 日")
                stat("記録の件数", value: "\(card.entryCount.formatted()) 件")
            }

            GridRow {
                stat("支出なしの日", value: "\(card.noSpendDays) 日")

                if let withinBudget = card.withinBudget {
                    stat("予算内の月", value: "\(withinBudget) か月")
                }
            }
        }
    }

    func stat(
        _ title: String,
        value: String
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(title)
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)
                .minimumScaleFactor(0.8)

            Text(value)
                .displayFont(.title3, weight: .bold)
                .foregroundStyle(Palette.accent)
                .monospacedDigit()
                .minimumScaleFactor(0.5)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private extension ReviewYearCardView {
    static let gap: CGFloat = 2

    static func draw(
        _ day: ReviewYearSummary.Day,
        in rect: CGRect,
        with context: GraphicsContext
    ) {
        let shape = Path(roundedRect: rect, cornerRadius: 2)

        switch day {
        case .recorded:
            context.fill(shape, with: .color(Palette.goldFace))

        case .empty:
            context.fill(shape, with: .color(Palette.accent.opacity(.soft)))

        case .upcoming:
            let line = Path(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5), cornerRadius: 2)
            context.stroke(line, with: .color(Palette.accent.opacity(.soft)), lineWidth: 0.5)
        }
    }
}
