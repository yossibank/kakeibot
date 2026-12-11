import Core
import SwiftUI

public extension View {
    func floatingCard() -> some View {
        modifier(FloatingCardBackground())
    }
}

private struct FloatingCardBackground: ViewModifier {
    @Environment(\.themeStyle.corner) private var corner

    func body(content: Content) -> some View {
        content
            .background(Palette.field, in: .rect(cornerRadius: corner.radius(Radius.xl)))
            .overlay {
                RoundedRectangle(cornerRadius: corner.radius(Radius.xl))
                    .stroke(Palette.outline, lineWidth: 1)
            }
            .shadow(color: Palette.shadow.opacity(.muted), radius: 20, y: 10)
    }
}
