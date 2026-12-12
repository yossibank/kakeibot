import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct RecordsAdjustmentSheet: View {
    @Environment(\.dismiss) private var dismiss

    let row: RecordsModel.AdjustmentRow
    let onDelete: () -> Void

    var body: some View {
        FittedSheet {
            VStack(spacing: Spacing.xl) {
                VStack(spacing: Spacing.s) {
                    Image(systemName: row.systemImage)
                        .sansFont(.title, weight: .light)
                        .foregroundStyle(Palette.accent)

                    SheetTitle(row.title)

                    AmountText(
                        row.adjustment.amount,
                        font: .size(.largeTitle, weight: .bold),
                        sign: .plus,
                        color: Palette.accentStrong
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)

                    Text(detail)
                        .textFont(.caption)
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                Text(note)
                    .textFont(.footnote)
                    .foregroundStyle(Palette.subtext)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                ChipButton(
                    deleteTitle,
                    systemImage: "trash",
                    size: .large
                ) {
                    onDelete()
                    dismiss()
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

private extension RecordsAdjustmentSheet {
    var note: String {
        row.refundTitle == nil
            ? "口座の残高だけを動かす記録です。\n支出や収入、予算には入りません。"
            : "立て替えた分を受け取った記録です。\n収入や予算には入りません。"
    }

    var deleteTitle: String {
        row.refundTitle == nil ? "削除して前の残高に戻す" : "受け取りを取り消す"
    }

    var detail: String {
        "\(row.detail)・\(PeriodText.weekdayDate(row.adjustment.date))"
    }
}
