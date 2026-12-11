import Core
import DesignSystem
import SwiftUI

struct ThemePreview: View {
    @Environment(\.themeStyle.corner) private var corner

    let palette: ThemePalette

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            VStack(alignment: .leading, spacing: Spacing.s) {
                Capsule()
                    .fill(Palette.subtext)
                    .frame(width: 24, height: 3)

                Text("¥1,280")
                    .displayFont(.footnote)
                    .foregroundStyle(Palette.accentStrong)

                Capsule()
                    .fill(Palette.accent)
                    .frame(height: 3)
            }
            .padding(Spacing.s)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: .rect(cornerRadius: corner.radius(Radius.s)))
            .overlay {
                RoundedRectangle(cornerRadius: corner.radius(Radius.s))
                    .stroke(Palette.outline, lineWidth: 0.5)
            }

            ForEach(Self.rows, id: \.self) { width in
                HStack(spacing: Spacing.s) {
                    Circle()
                        .fill(Palette.lit.opacity(.muted))
                        .frame(width: 10, height: 10)

                    Capsule()
                        .fill(Palette.text)
                        .frame(width: width, height: 3)

                    Spacer(minLength: 0)

                    Capsule()
                        .fill(Palette.hint)
                        .frame(width: 14, height: 3)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(Spacing.s)
        .frame(height: 132)
        .background(Palette.background, in: .rect(cornerRadius: corner.radius(Radius.l)))
        .environment(\.palette, palette)
    }
}

private extension ThemePreview {
    static let rows: [CGFloat] = [28, 20, 34]
}
