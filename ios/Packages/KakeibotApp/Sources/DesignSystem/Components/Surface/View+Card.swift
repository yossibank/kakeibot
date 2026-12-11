import Core
import SwiftUI

public extension View {
    func card(
        cornerRadius: CGFloat = Radius.xxl,
        isDashed: Bool = false
    ) -> some View {
        modifier(CardBackground(cornerRadius: cornerRadius, isDashed: isDashed))
    }
}

private struct CardBackground: ViewModifier {
    @Environment(\.themeStyle.corner) private var corner

    let cornerRadius: CGFloat
    let isDashed: Bool

    func body(content: Content) -> some View {
        content
            .background(Palette.card, in: .rect(cornerRadius: corner.radius(cornerRadius)))
            .overlay {
                RoundedRectangle(cornerRadius: corner.radius(cornerRadius))
                    .strokeBorder(
                        Palette.accent.opacity(isDashed ? .medium : .muted),
                        style: isDashed ? .dashed : StrokeStyle(lineWidth: 1)
                    )
            }
    }
}

#Preview {
    VStack(spacing: Spacing.l) {
        Text("今月の支出")
            .foregroundStyle(Palette.text)
            .frame(maxWidth: .infinity, minHeight: 120)
            .card()

        Text("予定の固定費")
            .foregroundStyle(Palette.text)
            .frame(maxWidth: .infinity, minHeight: 80)
            .card(isDashed: true)
    }
    .padding()
    .background(Palette.background)
}
