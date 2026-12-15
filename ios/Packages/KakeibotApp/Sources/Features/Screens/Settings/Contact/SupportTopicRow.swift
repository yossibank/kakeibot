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
                Image(systemName: topic.systemImage)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(isSelected ? .white : Palette.accent)
                    .frame(width: 30, height: 30)
                    .background {
                        if isSelected {
                            Circle()
                                .fill(LinearGradient.contactGold)
                        } else {
                            Circle()
                                .fill(Palette.cardTint)
                        }
                    }

                Text(topic.title)
                    .textFont(.subheadline, weight: isSelected ? .bold : nil)
                    .foregroundStyle(Palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Spacer(minLength: Spacing.s)

                SelectionMark(isSelected: isSelected)
            }
            .padding(.horizontal, Spacing.l)
            .frame(height: 48)
            .background(isSelected ? Palette.cardTint : .clear)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .animation(.snappy, value: isSelected)
    }
}
