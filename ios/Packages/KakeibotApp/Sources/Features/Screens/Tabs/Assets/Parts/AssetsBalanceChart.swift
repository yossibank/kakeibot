import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct AssetsBalanceChart: View {
    static let netWorthColor = Palette.subtext

    let months: [AssetsModel.MonthTotal]
    let showsNetWorth: Bool
    let selected: Int?
    let onSelect: (YearMonth?) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            header

            VStack(spacing: 8) {
                plot
                    .frame(height: Self.plotHeight)

                monthLabels
            }
            .overlay {
                columns
            }
        }
    }
}

private extension AssetsBalanceChart {
    var header: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            if let change = changeText {
                Text(change)
                    .textFont(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(Palette.accent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 0)

            if showsNetWorth {
                legend("手元のお金", color: Palette.accent, isDotted: false)
                legend("純資産", color: Self.netWorthColor, isDotted: true)
            }
        }
    }

    var plot: some View {
        GeometryReader { proxy in
            let points = points(of: months.map(\.total), in: proxy.size)
            let netWorthPoints = showsNetWorth
                ? self.points(of: months.map(\.netWorth), in: proxy.size)
                : []

            ZStack {
                if points.indices.contains(shownIndex) {
                    band(at: points[shownIndex], in: proxy.size)
                }

                grid(in: proxy.size)

                lines(points, netWorthPoints: netWorthPoints, in: proxy.size)

                ForEach(points.indices, id: \.self) { index in
                    dot(isShown: index == shownIndex, color: Palette.accentStrong)
                        .position(points[index])
                }

                if netWorthPoints.indices.contains(shownIndex) {
                    dot(isShown: true, color: Self.netWorthColor)
                        .position(netWorthPoints[shownIndex])
                }

                if let selected,
                   points.indices.contains(selected) {
                    bubble(months[selected], beside: points[selected], in: proxy.size)
                        .id(selected)
                        .transition(.opacity.combined(with: .scale(scale: 0.9))
                            .combined(with: .offset(y: 8)))
                }
            }
        }
    }

    var monthLabels: some View {
        HStack(spacing: 0) {
            ForEach(months.indices, id: \.self) { index in
                let isShown = index == shownIndex

                Text("\(months[index].month.month)月")
                    .textFont(size: .micro, weight: isShown ? .bold : .regular)
                    .foregroundStyle(isShown ? Palette.accentStrong : Palette.hint)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(
                        Palette.lit.opacity(.subtle).opacity(isShown ? 1 : 0),
                        in: Capsule()
                    )
                    .frame(maxWidth: .infinity)
            }
        }
    }

    var columns: some View {
        HStack(spacing: 0) {
            ForEach(months.indices, id: \.self) { index in
                Button {
                    withAnimation(.snappy) {
                        onSelect(index == selected ? nil : months[index].month)
                    }
                } label: {
                    Color.clear
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
    }

    func band(
        at point: CGPoint,
        in size: CGSize
    ) -> some View {
        LinearGradient(
            colors: [Palette.lit.opacity(.soft), Palette.lit.opacity(0)],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(width: step(in: size))
        .clipShape(.rect(cornerRadius: 12))
        .position(x: point.x, y: size.height / 2)
    }

    func lines(
        _ points: [CGPoint],
        netWorthPoints: [CGPoint],
        in size: CGSize
    ) -> some View {
        ZStack {
            area(points, in: size)
                .fill(
                    LinearGradient(
                        colors: [Palette.accent.opacity(.muted), Palette.accent.opacity(0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            curve(netWorthPoints)
                .stroke(
                    Self.netWorthColor.opacity(.strong),
                    style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [2, 5])
                )

            curve(points)
                .stroke(
                    LinearGradient(
                        colors: [
                            Palette.accent.opacity(.medium),
                            Palette.accent,
                            Palette.accentStrong
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
                )
                .shadow(color: Palette.glow, radius: 6, y: 4)
        }
    }

    func bubble(
        _ month: AssetsModel.MonthTotal,
        beside point: CGPoint,
        in size: CGSize
    ) -> some View {
        let isLeading = point.x > size.width / 2
        let edge = point.x + (isLeading ? -1 : 1) * (step(in: size) / 2 + 4)
        let width = isLeading ? edge : size.width - edge
        let top = min(max(point.y - Self.bubbleHeight / 2, 0), size.height - Self.bubbleHeight)

        return bubbleCard(month)
            .fixedSize()
            .frame(width: max(width, 0), alignment: isLeading ? .trailing : .leading)
            .frame(maxWidth: .infinity, alignment: isLeading ? .leading : .trailing)
            .frame(maxHeight: .infinity, alignment: .top)
            .offset(y: top)
    }

    func bubbleCard(_ month: AssetsModel.MonthTotal) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title(of: month))
                .textFont(size: .micro, weight: .bold)
                .foregroundStyle(Palette.accent)

            bubbleRow(month.total, color: Palette.accent, isDotted: false)

            if showsNetWorth {
                bubbleRow(month.netWorth, color: Self.netWorthColor, isDotted: true)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Palette.cardTop, in: .rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Palette.hairline)
        }
        .shadow(color: Palette.softShadow, radius: 10, y: 4)
    }

    func bubbleRow(
        _ amount: Int,
        color: Color,
        isDotted: Bool
    ) -> some View {
        HStack(spacing: 8) {
            swatch(color: color, isDotted: isDotted)

            AmountText(amount, font: .size(.small), color: Palette.text)
                .lineLimit(1)
        }
    }

    func legend(
        _ title: String,
        color: Color,
        isDotted: Bool
    ) -> some View {
        HStack(spacing: 4) {
            swatch(color: color, isDotted: isDotted)

            Text(title)
                .textFont(size: .micro)
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .fixedSize()
        }
    }

    func swatch(
        color: Color,
        isDotted: Bool
    ) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 1, y: 1))
            path.addLine(to: CGPoint(x: 13, y: 1))
        }
        .stroke(
            color,
            style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: isDotted ? [2, 4] : [])
        )
        .frame(width: 14, height: 2)
    }

    func dot(
        isShown: Bool,
        color: Color
    ) -> some View {
        let size: CGFloat = isShown ? 12 : 6

        return Circle()
            .fill(isShown ? color : Palette.cardTop)
            .frame(width: size, height: size)
            .overlay {
                Circle()
                    .strokeBorder(isShown ? Palette.cardTop : color, lineWidth: isShown ? 2.5 : 1.5)
            }
            .background {
                if isShown {
                    Circle()
                        .fill(color.opacity(.soft))
                        .frame(width: 26, height: 26)
                }
            }
    }

    func grid(in size: CGSize) -> some View {
        Path { path in
            for ratio in [0, 0.5, 1] {
                let y = Self.inset + (size.height - Self.inset * 2) * ratio
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }
        }
        .stroke(Palette.line, style: StrokeStyle(lineWidth: 1, dash: [2, 4]))
    }
}

private extension AssetsBalanceChart {
    static let plotHeight: CGFloat = 132
    static let bubbleHeight: CGFloat = 64
    static let inset: CGFloat = 14

    var shownIndex: Int {
        selected ?? months.count - 1
    }

    var changeText: String? {
        guard months.count > 1,
              let first = months.first,
              let last = months.last else {
            return nil
        }

        guard let selected else {
            return "\(months.count) か月で \(Yen.text(last.total - first.total, sign: .plus))"
        }

        guard selected > 0,
              months.indices.contains(selected) else {
            return nil
        }

        return "前の月より \(Yen.text(months[selected].total - months[selected - 1].total, sign: .plus))"
    }

    var values: [Int] {
        months.map(\.total) + (showsNetWorth ? months.map(\.netWorth) : [])
    }

    func title(of month: AssetsModel.MonthTotal) -> String {
        month == months.last ? "\(month.month.month)月（今）" : "\(month.month.month)月末"
    }

    func curve(_ points: [CGPoint]) -> Path {
        Path { path in
            guard let first = points.first else {
                return
            }

            path.move(to: first)
            addCurves(through: points, to: &path)
        }
    }

    func area(
        _ points: [CGPoint],
        in size: CGSize
    ) -> Path {
        Path { path in
            guard let first = points.first,
                  let last = points.last else {
                return
            }

            path.move(to: CGPoint(x: first.x, y: size.height))
            path.addLine(to: first)
            addCurves(through: points, to: &path)
            path.addLine(to: CGPoint(x: last.x, y: size.height))
            path.closeSubpath()
        }
    }

    func step(in size: CGSize) -> CGFloat {
        size.width / CGFloat(max(months.count, 1))
    }

    func addCurves(
        through points: [CGPoint],
        to path: inout Path
    ) {
        for (from, to) in zip(points, points.dropFirst()) {
            let middle = (from.x + to.x) / 2

            path.addCurve(
                to: to,
                control1: CGPoint(x: middle, y: from.y),
                control2: CGPoint(x: middle, y: to.y)
            )
        }
    }

    func points(
        of values: [Int],
        in size: CGSize
    ) -> [CGPoint] {
        let low = self.values.min() ?? 0
        let high = self.values.max() ?? 0
        let range = CGFloat(max(high - low, 1))
        let step = step(in: size)

        return values.enumerated().map { index, total in
            let ratio = high == low ? 0.5 : CGFloat(total - low) / range
            let x = step * (CGFloat(index) + 0.5)
            let y = Self.inset + (size.height - Self.inset * 2) * (1 - ratio)
            return CGPoint(x: x, y: y)
        }
    }
}
