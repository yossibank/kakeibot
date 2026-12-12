import DesignSystem
import FeatureModels
import SwiftUI

struct ReviewYearCardView: View {
    let card: ReviewYearSummary

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            heading

            VStack(alignment: .leading, spacing: Spacing.s) {
                pattern

                legend
            }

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
        VStack(spacing: Spacing.xxs) {
            dayMarks

            cells
                .overlay(alignment: .leading) {
                    monthTitles
                        .offset(x: -Self.gutter)
                }
        }
        .padding(.leading, Self.gutter)
    }

    var dayMarks: some View {
        HStack(spacing: 0) {
            ForEach(0..<card.columns, id: \.self) { column in
                Color.clear
                    .frame(height: Self.markHeight)
                    .overlay {
                        if let mark = card.marks.first(where: { $0.column == column }) {
                            Text(mark.title)
                                .fixedSize()
                        }
                    }
            }
        }
        .font(.system(size: Self.markSize))
        .monospacedDigit()
        .foregroundStyle(Palette.subtext)
    }

    var monthTitles: some View {
        VStack(spacing: 0) {
            ForEach(Array(card.months.enumerated()), id: \.offset) { _, month in
                Color.clear
                    .overlay(alignment: .leading) {
                        Text(month.title)
                            .fixedSize()
                    }
            }
        }
        .frame(width: Self.gutter)
        .padding(.bottom, Self.gap)
        .font(.system(size: Self.markSize))
        .monospacedDigit()
        .foregroundStyle(Palette.subtext)
    }

    var legend: some View {
        HStack(spacing: Spacing.m) {
            ForEach(card.kinds, id: \.self) { kind in
                HStack(spacing: Spacing.xs) {
                    Canvas { context, size in
                        Self.draw(kind, in: CGRect(origin: .zero, size: size), with: context)
                    }
                    .frame(width: Self.swatch, height: Self.swatch)

                    Text(Self.title(of: kind))
                        .textFont(.caption2)
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
        }
    }

    var cells: some View {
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
    static let gutter: CGFloat = 26
    static let markHeight: CGFloat = 11
    static let markSize: CGFloat = 8
    static let swatch: CGFloat = 9

    static func title(of kind: ReviewYearSummary.Day) -> String {
        switch kind {
        case .recorded: "記録した日"
        case .empty: "記録の無い日"
        case .upcoming: "これから"
        }
    }

    static func draw(
        _ day: ReviewYearSummary.Day,
        in rect: CGRect,
        with context: GraphicsContext
    ) {
        let radius = rect.width * 0.22
        let line = Path(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5), cornerRadius: radius)

        switch day {
        case .recorded:
            let shape = Path(roundedRect: rect, cornerRadius: radius)
            context.fill(shape, with: .color(Palette.goldFace))

        case .empty:
            context.stroke(line, with: .color(Palette.accent.opacity(.medium)), lineWidth: 0.75)

        case .upcoming:
            context.stroke(
                line,
                with: .color(Palette.accent.opacity(.medium)),
                style: StrokeStyle(lineWidth: 0.75, dash: [1.5, 1.5])
            )
        }
    }
}
