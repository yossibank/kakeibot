import Core
import DesignSystem
import SwiftUI

struct ThemeStyleBackdrop: View {
    @Environment(\.themeStyle.corner) private var corner

    let backdrop: ThemeBackdrop

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.m))

        Backdrop()
            .overlay {
                card
            }
            .environment(\.themeStyle.backdrop, backdrop)
            .frame(maxWidth: .infinity)
            .frame(height: Self.height)
            .clipShape(shape)
            .overlay {
                shape
                    .strokeBorder(Palette.line, lineWidth: 1)
            }
    }
}

private extension ThemeStyleBackdrop {
    var card: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Capsule()
                .fill(Palette.accent.opacity(.medium))
                .frame(width: 32, height: 4)

            Capsule()
                .fill(Palette.subtext.opacity(.muted))
                .frame(height: 4)

            Capsule()
                .fill(Palette.subtext.opacity(.muted))
                .frame(width: 40, height: 4)
        }
        .padding(Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.m)
    }
}

private extension ThemeStyleBackdrop {
    static let height: CGFloat = 112
}
