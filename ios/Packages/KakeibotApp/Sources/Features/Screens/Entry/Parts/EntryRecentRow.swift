import Core
import DesignSystem
import SwiftUI

struct EntryRecentRow<Content: View>: View {
    let title: String

    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title)
                .textFont(.caption2, weight: .bold)
                .foregroundStyle(Palette.subtext)
                .padding(.horizontal, Spacing.xs)

            ScrollView(.horizontal) {
                VStack(alignment: .leading, spacing: Spacing.s) {
                    content
                }
                .padding(.vertical, 1)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        }
    }
}
