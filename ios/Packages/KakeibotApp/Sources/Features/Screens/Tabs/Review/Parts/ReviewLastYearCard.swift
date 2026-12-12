import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct ReviewLastYearCard: View {
    let lastYear: ReviewLastYear
    let isUnlocked: Bool
    let onOpen: (ReviewModel.Share) -> Void
    let onUnlock: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardHeader("\(lastYear.name)と比べる")

            totals

            if !lastYear.rows.isEmpty {
                Divider()
                    .overlay(Palette.hairline)
                    .padding(.vertical, Spacing.m)

                if isUnlocked {
                    rows
                } else {
                    lockedRows
                }
            }
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .sharesTextScale(id: lastYear.rows.map(\.name))
    }
}

private extension ReviewLastYearCard {
    var totals: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.m) {
                AmountText(lastYear.total, type: .expense, font: .size(.title2))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)

                Spacer(minLength: 0)

                changeText(lastYear.change, size: .callout)
            }

            Text("\(lastYear.note)は \(Yen.text(lastYear.previousTotal))")
                .textFont(.caption)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }

    var rows: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            ForEach(lastYear.rows) { row in
                Button {
                    if let share = row.share {
                        onOpen(share)
                    }
                } label: {
                    label(row)
                }
                .buttonStyle(.plain)
                .allowsHitTesting(row.share != nil)
            }

            Text("薄い棒が\(lastYear.name)です")
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }

    var lockedRows: some View {
        VStack(spacing: Spacing.m) {
            rows
                .blur(radius: 6)
                .allowsHitTesting(false)
                .clipped()

            CardButton("カテゴリごとに比べる（Pro）", style: .filled, action: onUnlock)
        }
    }

    func label(_ row: ReviewLastYear.Row) -> some View {
        HStack(spacing: Spacing.m) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.m) {
                    Text(row.name)
                        .textFont(.subheadline)
                        .foregroundStyle(Palette.text)
                        .sharedTextScale()
                        .frame(maxWidth: .infinity, alignment: .leading)

                    changeText(row.change, size: .subheadline)
                }

                bar(row.amount)
                    .foregroundStyle(Palette.gold)

                bar(row.previousAmount)
                    .foregroundStyle(Palette.accent.opacity(.muted))
            }

            DisclosureMark()
                .opacity(row.share == nil ? 0 : 1)
        }
        .contentShape(.rect)
    }

    func changeText(
        _ change: Int,
        size: FontSize
    ) -> some View {
        Text(Yen.text(change, sign: .plus))
            .displayFont(size, weight: .semibold)
            .monospacedDigit()
            .foregroundStyle(ReviewView.changeColor(change, of: .expense))
            .fixedSize()
    }

    func bar(_ amount: Int) -> some View {
        let ratio = CGFloat(amount) / CGFloat(max(lastYear.largest, 1))

        return GeometryReader { proxy in
            Capsule()
                .frame(width: proxy.size.width * ratio)
        }
        .frame(height: Self.barHeight)
    }
}

private extension ReviewLastYearCard {
    static let barHeight: CGFloat = 6
}
