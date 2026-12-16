import Core
import DesignSystem
import SwiftUI

struct FeedbackTopicTile: View {
    @Environment(\.themeStyle.corner) private var corner

    let topic: FeedbackTopic
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.xl))

        Button(action: action) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(alignment: .top) {
                    ContactTopicBadge(
                        systemImage: topic.systemImage,
                        tint: topic.tint,
                        size: 40,
                        isSelected: isSelected
                    )

                    Spacer(minLength: 0)

                    if isSelected {
                        SelectionMark(isSelected: true)
                    }
                }

                Text(topic.title)
                    .textFont(.subheadline, weight: .bold)
                    .foregroundStyle(Palette.text)
                    .padding(.top, Spacing.xs)

                Text(topic.detail)
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.m)
            .background(isSelected ? Palette.cardTint : Palette.field, in: shape)
            .overlay {
                shape
                    .strokeBorder(
                        isSelected ? Palette.accent : Palette.accent.opacity(.soft),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            }
            .shadow(color: isSelected ? Palette.softShadow : .clear, radius: 8, y: 4)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .animation(.snappy, value: isSelected)
    }
}
