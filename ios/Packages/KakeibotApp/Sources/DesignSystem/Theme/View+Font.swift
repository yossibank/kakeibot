import Core
import SwiftUI

public extension View {
    func displayFont(
        _ size: FontSize,
        weight: Font.Weight? = nil
    ) -> some View {
        modifier(RoleFont(role: .display, size: size, weight: weight))
    }

    func sansFont(
        _ size: FontSize,
        weight: Font.Weight = .regular
    ) -> some View {
        modifier(SansFont(size: size, weight: weight))
    }

    func textFont(
        _ size: FontSize,
        weight: Font.Weight? = nil
    ) -> some View {
        modifier(RoleFont(role: .text, size: size, weight: weight))
    }
}

private struct RoleFont: ViewModifier {
    @Environment(\.themeStyle.displayFont) private var displayFont
    @Environment(\.themeStyle.textFont) private var textFont
    @Environment(\.themeStyle.textSize.scale) private var textSize
    @Environment(\.sharedTextScale) private var shared

    let role: Role
    let size: FontSize
    let weight: Font.Weight?

    func body(content: Content) -> some View {
        let font = role == .display ? displayFont : textFont

        return content.font(
            .themed(
                size,
                weight: weight,
                in: font,
                scale: textSize,
                shared: shared
            )
        )
    }
}

private extension RoleFont {
    enum Role {
        case display
        case text
    }
}

private struct SansFont: ViewModifier {
    @Environment(\.themeStyle.textSize.scale) private var textSize
    @Environment(\.sharedTextScale) private var shared

    let size: FontSize
    let weight: Font.Weight

    func body(content: Content) -> some View {
        content.font(.sans(size, weight: weight, scale: textSize, shared: shared))
    }
}
