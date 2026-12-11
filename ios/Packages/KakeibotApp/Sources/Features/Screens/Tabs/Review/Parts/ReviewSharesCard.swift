import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct ReviewSharesCard: View {
    let title: String
    let type: Entry.Kind?
    let shares: [ReviewModel.Share]
    let total: Total?
    let onOpen: (ReviewModel.Share) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardHeader(title)

            content
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .sharesTextScale(id: shares.map(\.name))
    }
}

extension ReviewSharesCard {
    struct Total {
        let title: String
        let amount: Int
    }
}

private extension ReviewSharesCard {
    var content: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            if shares.isEmpty {
                Text("この期間の記録はありません")
                    .textFont(.footnote)
                    .foregroundStyle(Palette.subtext)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.xl)
            } else {
                if let total {
                    DonutChart(Self.slices(shares)) { id in
                        if let share = shares.first(where: { $0.id == id }) {
                            onOpen(share)
                        }
                    }
                    .frame(width: 180, height: 180)
                    .overlay {
                        center(total)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.xs)

                    if let others = Self.otherShares(shares) {
                        HStack(spacing: Spacing.s) {
                            Circle()
                                .fill(Palette.hint)
                                .frame(width: 8, height: 8)

                            Text("その他 \(others.count) 件")
                                .textFont(.caption)
                                .foregroundStyle(Palette.subtext)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }

                let percents = ReviewText.shares(shares.map(\.amount))
                let items = Array(zip(shares, percents))

                ForEach(items, id: \.0.id) { share, percent in
                    Button {
                        onOpen(share)
                    } label: {
                        label(share, percent: percent)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    func center(_ total: Total) -> some View {
        VStack(spacing: Spacing.xxs) {
            Text(total.title)
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)

            AmountText(total.amount, type: type, font: .size(.callout))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .padding(.horizontal, 36)
    }

    func label(
        _ share: ReviewModel.Share,
        percent: String?
    ) -> some View {
        HStack(spacing: Spacing.m) {
            HStack(spacing: Spacing.s) {
                if total != nil {
                    Circle()
                        .fill(Self.color(of: share, in: shares))
                        .frame(width: 8, height: 8)
                }

                IconBadge(share.icon, size: 26)
            }

            VStack(spacing: Spacing.s) {
                HStack(spacing: Spacing.m) {
                    labelName(share, percent: percent)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    labelAmount(share)
                        .layoutPriority(1)
                }

                if let usage = share.usage {
                    BudgetUsageBar(usage)
                }
            }

            DisclosureMark()
        }
        .contentShape(.rect)
    }

    func labelAmount(_ share: ReviewModel.Share) -> some View {
        VStack(alignment: .trailing, spacing: Spacing.xxs) {
            AmountText(share.amount, type: type, font: .size(.callout))
                .fixedSize()

            if let usage = share.usage {
                Text(ReviewText.budget(usage))
                    .textFont(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(usage.isOver ? Palette.negative : Palette.subtext)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
    }

    func labelName(
        _ share: ReviewModel.Share,
        percent: String?
    ) -> some View {
        ZStack(alignment: .leading) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(verbatim: " ")
                    .textFont(.subheadline)

                Text(verbatim: " ")
                    .textFont(.caption)
            }
            .hidden()

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(share.name)
                    .textFont(.subheadline)
                    .foregroundStyle(Palette.text)
                    .sharedTextScale()

                if let percent {
                    Text(percent)
                        .textFont(.caption)
                        .monospacedDigit()
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .fixedSize()
                }
            }
        }
    }
}

private extension ReviewSharesCard {
    static let chartLimit = 5
    static let minorRatio = 0.05

    static func otherShares(_ shares: [ReviewModel.Share]) -> [ReviewModel.Share]? {
        let main = shares
            .prefix(chartLimit)
            .prefix(while: { $0.ratio >= minorRatio })

        let others = Array(shares.dropFirst(main.count))

        return others.count > 1 ? others : nil
    }

    static func color(
        of share: ReviewModel.Share,
        in shares: [ReviewModel.Share]
    ) -> Color {
        let others = otherShares(shares) ?? []
        return others.contains { $0.id == share.id } ? Palette.hint : color(of: share)
    }

    static func color(of share: ReviewModel.Share) -> Color {
        share.icon.flatMap { Color(hex: $0.color) } ?? Palette.accent
    }

    static func slices(_ shares: [ReviewModel.Share])
        -> [DonutChart<ReviewModel.Share.Key?>.Slice] {
        let others = otherShares(shares) ?? []
        let main = shares.dropLast(others.count)

        let slices = main.map { share in
            DonutChart<ReviewModel.Share.Key?>.Slice(
                id: share.id,
                value: share.amount,
                color: color(of: share)
            )
        }

        guard !others.isEmpty else {
            return slices
        }

        let other = DonutChart<ReviewModel.Share.Key?>.Slice(
            id: nil,
            value: others.reduce(0) { $0 + $1.amount },
            color: Palette.hint
        )

        return slices + [other]
    }
}
