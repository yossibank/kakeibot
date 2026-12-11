import Core
import DesignSystem
import SwiftUI

struct FeatureArtPhone<Content: View>: View {
    @Environment(\.themeStyle.corner) private var corner

    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: Spacing.xs) {
            Capsule()
                .fill(Palette.text.opacity(.strong))
                .frame(width: 22, height: 5)

            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .padding(.horizontal, Spacing.s)
        .padding(.top, Spacing.xs)
        .padding(.bottom, Spacing.s)
        .frame(width: 84, height: 150)
        .background(Palette.background, in: .rect(cornerRadius: Radius.l))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.l)
                .stroke(Palette.text.opacity(.strong), lineWidth: 2.5)
        }
        .shadow(color: Palette.shadow.opacity(.medium), radius: 5, y: 2)
    }
}
