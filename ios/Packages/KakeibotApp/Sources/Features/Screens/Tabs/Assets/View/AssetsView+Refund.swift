import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension AssetsView {
    var refundCard: some View {
        let rows = model.output.pendingRefunds

        return VStack(alignment: .leading, spacing: 0) {
            CardHeader("これから戻るお金", note: "手元のお金には入っていません")

            AmountText(
                model.output.pendingRefundTotal,
                font: .size(.title2, weight: .semibold),
                color: Palette.accentStrong
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.bottom, Spacing.s)

            ForEach(rows) { row in
                Button {
                    model.present(.refund(row))
                } label: {
                    refundRow(row)
                }
                .buttonStyle(.plain)
                .topHairline()
            }
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.s)
        .card()
    }
}

private extension AssetsView {
    func refundRow(_ row: EntryRowItem) -> some View {
        HStack(spacing: Spacing.m) {
            IconBadge(row.icon, size: 28)

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(row.title)
                    .textFont(.subheadline)
                    .foregroundStyle(Palette.text)

                if let detail = row.detail {
                    Text(detail)
                        .textFont(.caption)
                        .foregroundStyle(Palette.subtext)
                }
            }
            .lineLimit(1)

            Spacer(minLength: 8)

            AmountText(
                row.refund?.amount ?? 0,
                font: .size(.callout),
                color: Palette.accentStrong
            )
            .lineLimit(1)
            .layoutPriority(1)

            DisclosureMark(.strongLink)
                .foregroundStyle(Palette.accent)
        }
        .padding(.vertical, Spacing.m)
        .contentShape(.rect)
    }
}
