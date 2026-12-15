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
                    badge

                    Spacer(minLength: 0)

                    if isSelected {
                        SelectionMark(isSelected: true)
                    }
                }

                Text(topic.title)
                    .textFont(.subheadline, weight: .bold)
                    .foregroundStyle(Palette.text)
                    .padding(.top, Spacing.xxs)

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
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .animation(.snappy, value: isSelected)
    }
}

private extension FeedbackTopicTile {
    @ViewBuilder
    var badge: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.m))

        Image(systemName: topic.systemImage)
            .font(.system(size: 17, weight: .regular))
            .foregroundStyle(isSelected ? .white : Palette.accent)
            .frame(width: 36, height: 36)
            .background {
                if isSelected {
                    shape
                        .fill(LinearGradient.contactGold)
                } else {
                    shape
                        .fill(Palette.cardTint)
                }
            }
    }
}
