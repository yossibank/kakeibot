import Core
import DesignSystem
import SwiftUI

struct RecordsDayTotals: View {
    let day: EntryDay
    let isCompact: Bool

    var body: some View {
        HStack(spacing: Spacing.s) {
            if day.expenseTotal > 0 {
                total("支出", amount: day.expenseTotal, type: .expense)
            }

            if day.incomeTotal > 0 {
                total("収入", amount: day.incomeTotal, type: .income)
            }
        }
    }
}

private extension RecordsDayTotals {
    func total(
        _ title: String,
        amount: Int,
        type: Entry.Kind
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            Text(title)
                .textFont(.caption2)
                .foregroundStyle(Palette.hint)

            AmountText(
                amount,
                type: type,
                font: .size(.footnote),
                isCompact: isCompact
            )
        }
    }
}
