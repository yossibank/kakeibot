import DesignSystem
import FeatureModels
import SwiftUI

struct ReviewYearPattern: View {
    let card: ReviewYearSummary
    let rowHeight: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            VStack(spacing: Spacing.xxs) {
                dayMarks

                cells
                    .overlay(alignment: .leading) {
                        monthTitles
                            .offset(x: -Self.gutter)
                    }
            }
            .padding(.leading, Self.gutter)

            legend
        }
    }
}

private extension ReviewYearPattern {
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
                Text(month.title)
                    .fixedSize()
                    .frame(width: Self.gutter, height: rowHeight, alignment: .leading)
            }
        }
        .font(.system(size: Self.markSize))
        .monospacedDigit()
        .foregroundStyle(Palette.subtext)
    }

    var cells: some View {
        Canvas { context, size in
            let step = size.width / CGFloat(card.columns)

            for (row, month) in card.months.enumerated() {
                for (column, day) in month.days.enumerated() {
                    let rect = CGRect(
                        x: CGFloat(column) * step,
                        y: CGFloat(row) * rowHeight + Self.gap / 2,
                        width: step - Self.gap,
                        height: rowHeight - Self.gap
                    )

                    Self.draw(day, isLongest: card.isLongest(day), in: rect, with: context)
                }
            }
        }
        .frame(height: rowHeight * CGFloat(card.months.count))
    }

    var legend: some View {
        RowOrColumnLayout(rowSpacing: Spacing.s, columnSpacing: Spacing.xs) {
            HStack(spacing: Spacing.s) {
                legendItem("続くほど濃く", days: Self.sampleRuns.map { .recorded(run: $0) })
                legendItem("いちばん続いた", days: [.recorded(run: card.longest)], isLongest: true)
            }

            HStack(spacing: Spacing.s) {
                legendItem("記録なし", days: [.empty])

                if card.hasUpcoming {
                    legendItem("これから", days: [.upcoming])
                }
            }
        }
    }

    func legendItem(
        _ title: String,
        days: [ReviewYearSummary.Day],
        isLongest: Bool = false
    ) -> some View {
        HStack(spacing: Spacing.xs) {
            HStack(spacing: Self.gap) {
                ForEach(days, id: \.self) { day in
                    Canvas { context, size in
                        let rect = CGRect(origin: .zero, size: size)
                        Self.draw(day, isLongest: isLongest, in: rect, with: context)
                    }
                    .frame(width: Self.swatch.width, height: Self.swatch.height)
                }
            }

            Text(title)
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)
                .fixedSize()
        }
    }
}

private extension ReviewYearPattern {
    static let gap: CGFloat = 2
    static let gutter: CGFloat = 26
    static let markHeight: CGFloat = 11
    static let markSize: CGFloat = 8
    static let dotSize: CGFloat = 2.2
    static let swatch = CGSize(width: 7.5, height: 10)
    static let sampleRuns = [1, 7, 14]

    static func draw(
        _ day: ReviewYearSummary.Day,
        isLongest: Bool,
        in rect: CGRect,
        with context: GraphicsContext
    ) {
        switch day {
        case let .recorded(run):
            let depth = isLongest ? 1 : min(0.42 + Double(run) / 30, 0.88)
            fill(rect, depth: depth, isLongest: isLongest, with: context)

        case .empty:
            let dot = CGRect(
                x: rect.midX - dotSize / 2,
                y: rect.midY - dotSize / 2,
                width: dotSize,
                height: dotSize
            )

            context.fill(Path(ellipseIn: dot), with: .color(Palette.accent.opacity(.medium)))

        case .upcoming:
            let line = Path(
                roundedRect: rect.insetBy(dx: 0.5, dy: 0.5),
                cornerRadius: rect.width * 0.25
            )

            context.stroke(
                line,
                with: .color(Palette.accent.opacity(.muted)),
                style: StrokeStyle(lineWidth: 0.6, dash: [1.5, 1.5])
            )
        }
    }

    static func fill(
        _ rect: CGRect,
        depth: Double,
        isLongest: Bool,
        with context: GraphicsContext
    ) {
        let shape = Path(roundedRect: rect, cornerRadius: rect.width * 0.25)
        let shine = CGRect(x: rect.minX + 1, y: rect.minY + 0.7, width: rect.width - 2, height: 1)

        let colors = isLongest
            ? [Palette.accentStrong, Palette.accent]
            : [Palette.goldFace.opacity(depth), Palette.goldShade.opacity(depth)]

        if isLongest {
            var glow = context
            glow.addFilter(.shadow(color: Palette.accentStrong.opacity(.medium), radius: 3))
            glow.fill(shape, with: .color(Palette.accentStrong))
        }

        context.fill(
            shape,
            with: .linearGradient(
                Gradient(colors: colors),
                startPoint: rect.origin,
                endPoint: CGPoint(x: rect.maxX, y: rect.maxY)
            )
        )

        context.fill(
            Path(roundedRect: shine, cornerRadius: 0.5),
            with: .color(.white.opacity(0.35 * depth))
        )
    }
}
