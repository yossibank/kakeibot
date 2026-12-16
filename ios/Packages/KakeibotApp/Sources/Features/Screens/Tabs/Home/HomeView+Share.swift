import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension HomeView {
    var shareCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardHeader("今月の内訳", note: Yen.text(model.output.monthExpense)) {
                HomeCardLink {
                    onAction(.showReview)
                }
            }

            if model.output.monthShares.isEmpty {
                Text("今月はまだ支出がありません")
                    .textFont(.footnote)
                    .foregroundStyle(Palette.subtext)
                    .padding(.vertical, Spacing.l)
            } else {
                HStack(spacing: Spacing.l) {
                    DonutChart(shareSlices, lineWidth: 12)
                        .frame(width: 96, height: 96)
                        .allowsHitTesting(false)

                    VStack(alignment: .leading, spacing: Spacing.s) {
                        ForEach(model.output.monthShares) { share in
                            shareRow(share)
                        }
                    }
                }
                .padding(.vertical, Spacing.m)
            }
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.s)
        .card()
        .sharesTextScale(id: model.output.monthShares.map(\.name))
    }
}

private extension HomeView {
    func shareRow(_ share: HomeShare) -> some View {
        HStack(spacing: Spacing.s) {
            Circle()
                .fill(Self.color(of: share))
                .frame(width: 8, height: 8)

            Text(share.name)
                .textFont(.caption)
                .foregroundStyle(Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer(minLength: Spacing.xs)

            Text(share.ratio, format: .percent.precision(.fractionLength(0)))
                .textFont(.caption, weight: .semibold)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)
        }
    }
}

private extension HomeView {
    var shareSlices: [DonutChart<EntryCategory.ID?>.Slice] {
        model.output.monthShares.map { share in
            DonutChart<EntryCategory.ID?>.Slice(
                id: share.id,
                value: share.amount,
                color: Self.color(of: share)
            )
        }
    }

    static func color(of share: HomeShare) -> Color {
        share.icon.flatMap { Color(hex: $0.color) } ?? Palette.subtext
    }
}
