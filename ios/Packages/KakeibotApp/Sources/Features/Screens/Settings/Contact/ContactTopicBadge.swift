import Core
import DesignSystem
import SwiftUI

struct ContactTopicBadge: View {
    @Environment(\.themeStyle.corner) private var corner

    let systemImage: String
    let tint: Color
    let size: CGFloat
    let isSelected: Bool

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(size * 0.3))

        Image(systemName: systemImage)
            .font(.system(size: size * 0.44, weight: .medium))
            .foregroundStyle(isSelected ? .white : tint)
            .frame(width: size, height: size)
            .background {
                if isSelected {
                    shape
                        .fill(tint.gradient)
                        .shadow(color: tint.opacity(.muted), radius: 4, y: 2)
                } else {
                    shape
                        .fill(tint.opacity(.subtle))
                }
            }
            .animation(.snappy, value: isSelected)
    }
}
