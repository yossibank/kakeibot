import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct RecordsAdjustmentRow: View {
    @Environment(\.themeStyle.rowSpacing) private var rowSpacing

    let row: RecordsModel.AdjustmentRow

    var body: some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: row.systemImage)
                .sansFont(.footnote, weight: .light)
                .foregroundStyle(Palette.accent)
                .frame(width: 21, height: 21)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(row.title)
                    .textFont(.subheadline)
                    .foregroundStyle(Palette.text)

                Text(row.detail)
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.vertical, rowSpacing.padding)

            Spacer(minLength: 8)

            AmountText(
                row.adjustment.amount,
                font: .size(.callout),
                sign: .plus,
                color: Palette.subtext
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .layoutPriority(2)
        }
        .frame(minHeight: rowSpacing.minHeight)
        .contentShape(.rect)
    }
}

extension RecordsAdjustmentRow {
    nonisolated static let title = "残高の調整"
    nonisolated static let systemImage = "scalemass"
}

extension RecordsModel.AdjustmentRow {
    var title: String {
        refundTitle == nil ? RecordsAdjustmentRow.title : "立て替えの受け取り"
    }

    var systemImage: String {
        refundTitle == nil ? RecordsAdjustmentRow.systemImage : "arrow.uturn.backward"
    }

    var detail: String {
        [refundTitle, walletName].compactMap(\.self).joined(separator: "・")
    }
}
