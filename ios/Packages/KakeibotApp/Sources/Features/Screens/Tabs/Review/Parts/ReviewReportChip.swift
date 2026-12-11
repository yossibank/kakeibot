import DesignSystem
import SwiftUI

struct ReviewReportChip: View {
    let systemImage: String
    let title: String

    var body: some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: systemImage)
                .sansFont(.caption2, weight: .bold)

            Text(title)
                .textFont(.caption2, weight: .bold)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Palette.accent)
        .padding(.horizontal, Spacing.s)
        .padding(.vertical, Spacing.xs)
        .background(
            Palette.lit.opacity(.subtle),
            in: .rect(cornerRadius: ReviewReportRadius.block)
        )
    }
}
