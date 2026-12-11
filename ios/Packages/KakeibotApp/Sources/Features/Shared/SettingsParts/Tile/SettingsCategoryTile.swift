import Core
import DesignSystem
import SwiftUI

struct SettingsCategoryTile: View {
    @Environment(\.themeStyle.corner) private var corner

    let category: EntryCategory
    let icon: Icon?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        let color = isSelected ? Palette.accentStrong : Palette.subtext

        Button(action: action) {
            VStack(spacing: Spacing.xs) {
                IconImage(icon, size: 17)

                Text(category.name)
                    .textFont(size: .caption)
                    .lineLimit(1)
                    .minimumScaleFactor(TextScale.floor)
            }
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(
                SettingsTileStyle.fill(isSelected: isSelected),
                in: .rect(cornerRadius: corner.radius(Radius.m))
            )
            .overlay {
                RoundedRectangle(cornerRadius: corner.radius(Radius.m))
                    .stroke(SettingsTileStyle.stroke(isSelected: isSelected), lineWidth: 1)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
