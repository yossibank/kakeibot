import Core
import DesignSystem
import SwiftUI

struct SettingsWalletTile: View {
    let wallet: Wallet
    let icon: Icon?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        let color = isSelected ? Palette.accentStrong : Palette.subtext

        Button(action: action) {
            HStack(spacing: Spacing.s) {
                IconImage(icon, size: 13)

                Text(wallet.name)
                    .textFont(.caption)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(color)
            .padding(.horizontal, Spacing.m)
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(SettingsTileStyle.fill(isSelected: isSelected), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(SettingsTileStyle.stroke(isSelected: isSelected), lineWidth: 1)
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
