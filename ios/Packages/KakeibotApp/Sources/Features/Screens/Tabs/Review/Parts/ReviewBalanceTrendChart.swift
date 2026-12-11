import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct ReviewBalanceTrendChart: View {
    let trend: ReviewBalanceTrend
    let unit: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.m) {
                Text("\(trend.points.count) \(unit)の収支")
                    .textFont(.caption, weight: .bold)
                    .foregroundStyle(Palette.accent)

                Spacer(minLength: 0)

                legend("収入", color: Palette.accent)

                legend("支出", color: Palette.accentStrong)
            }

            HStack(alignment: .bottom, spacing: 0) {
                ForEach(trend.points) { point in
                    column(point)
                }
            }

            HStack {
                Text("黒字 \(trend.surplusCount) / \(trend.points.count)")

                Spacer(minLength: 8)

                Text("平均 \(Yen.text(trend.average, sign: .plus))")
                    .foregroundStyle(Palette.signed(trend.average, otherwise: Palette.accent))
            }
            .textFont(.caption2)
            .monospacedDigit()
            .foregroundStyle(Palette.subtext)
        }
        .padding(.top, Spacing.l)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Palette.hairline)
                .frame(height: 1)
                .padding(.top, Spacing.xs)
        }
    }
}

private extension ReviewBalanceTrendChart {
    func column(_ point: ReviewBalanceTrend.Point) -> some View {
        let isCurrent = point == trend.points.last
        let tint = Palette.signed(point.balance, otherwise: Palette.subtext)
        let label = isCurrent && point.balance >= 0
            ? Palette.accentStrong
            : tint

        return VStack(spacing: Spacing.xs) {
            Text(Yen.compactText(point.balance, sign: .plus))
                .textFont(size: .micro, weight: isCurrent ? .bold : .regular)
                .monospacedDigit()
                .foregroundStyle(label)
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            HStack(alignment: .bottom, spacing: Spacing.xs) {
                bar(point.income, color: Palette.accent)
                bar(point.expense, color: Palette.accentStrong)
            }
            .frame(height: Self.height, alignment: .bottom)

            Text(point.period.shortName)
                .textFont(size: .micro, weight: isCurrent ? .bold : .regular)
                .foregroundStyle(isCurrent ? Palette.accentStrong : Palette.hint)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .padding(.horizontal, Spacing.xs)
        .padding(.vertical, Spacing.s)
        .frame(maxWidth: .infinity)
        .background(
            Palette.lit.opacity(.subtle).opacity(isCurrent ? 1 : 0),
            in: .rect(cornerRadius: Radius.m)
        )
    }

    func bar(
        _ amount: Int,
        color: Color
    ) -> some View {
        Capsule()
            .fill(color.gradient)
            .overlay {
                Capsule()
                    .fill(RatioBar.sheen)
            }
            .frame(width: Self.barWidth, height: height(of: amount))
            .shadow(color: color.opacity(.muted), radius: 3, y: 1)
            .opacity(amount > 0 ? 1 : 0)
    }

    func legend(
        _ title: String,
        color: Color
    ) -> some View {
        HStack(spacing: Spacing.xs) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)

            Text(title)
                .textFont(size: .micro)
                .foregroundStyle(Palette.subtext)
        }
    }
}

private extension ReviewBalanceTrendChart {
    static let height: CGFloat = 96
    static let barWidth: CGFloat = 12

    func height(of amount: Int) -> CGFloat {
        guard trend.peak > 0 else {
            return Self.barWidth
        }

        return max(Self.height * CGFloat(amount) / CGFloat(trend.peak), Self.barWidth)
    }
}
