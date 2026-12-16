import Core
import DesignSystem
import SwiftUI

struct SupportTopicRow: View {
    let topic: SupportTopic
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.m) {
                ContactTopicBadge(
                    systemImage: topic.systemImage,
                    tint: topic.tint,
                    size: 32,
                    isSelected: isSelected
                )

                Text(topic.title)
                    .textFont(.subheadline, weight: isSelected ? .bold : nil)
                    .foregroundStyle(Palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Spacer(minLength: Spacing.s)

                SelectionMark(isSelected: isSelected)
            }
            .padding(.horizontal, Spacing.l)
            .frame(height: 52)
            .background(isSelected ? Palette.cardTint : .clear)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .animation(.snappy, value: isSelected)
    }
}
