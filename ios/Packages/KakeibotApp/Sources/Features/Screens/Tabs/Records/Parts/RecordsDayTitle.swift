import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct RecordsDayTitle: View {
    let date: LocalDate
    let today: LocalDate

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
            Text(PeriodText.day(date, today: today))
                .displayFont(.title3)
                .foregroundStyle(Palette.accentStrong)
                .fixedSize()

            Text("（\(date.weekday.shortName)）")
                .textFont(.caption)
                .foregroundStyle(date.tint ?? Palette.subtext)
                .fixedSize()

            if date == today {
                Text("今日")
                    .textFont(.caption2, weight: .semibold)
                    .foregroundStyle(Palette.accent)
                    .fixedSize()
                    .padding(.leading, -4)
            }
        }
    }
}
