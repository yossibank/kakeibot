import Core
import DesignSystem
import SwiftUI

struct ContactIntroCard: View {
    @Environment(\.themeStyle.corner) private var corner

    let systemImage: String
    let title: String
    let note: String

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.xl))

        HStack(spacing: Spacing.m) {
            Image(systemName: systemImage)
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(
                    LinearGradient.contactGold,
                    in: .rect(cornerRadius: corner.radius(Radius.m))
                )
                .shadow(color: Palette.glow, radius: 6, y: 3)

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title)
                    .displayFont(.callout)
                    .foregroundStyle(Palette.accentStrong)

                Text(note)
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(Spacing.l)
        .background(Palette.cardTint, in: shape)
        .overlay {
            shape
                .strokeBorder(Palette.accent.opacity(.soft), lineWidth: 1)
        }
    }
}
