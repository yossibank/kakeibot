import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension ThemeListView {
    var systemSection: some View {
        let isCurrent = model.input.current == .system
        let titleColor = isCurrent ? Palette.accentStrong : Palette.subtext

        return VStack(alignment: .leading, spacing: Spacing.m) {
            SettingsSectionTitle("自動")

            LazyVGrid(columns: Self.columns, spacing: Spacing.xl) {
                Button {
                    select(.system)
                } label: {
                    VStack(spacing: Spacing.s) {
                        framed(systemPreview, isCurrent: isCurrent)

                        Text(ThemeChoice.systemTitle)
                            .textFont(.footnote)
                            .foregroundStyle(titleColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
    }

    var systemPreview: some View {
        ThemePreview(palette: ThemePreset.white.palette)
            .overlay {
                ThemePreview(palette: ThemePreset.black.palette)
                    .mask {
                        HStack(spacing: 0) {
                            Color.clear
                            Color.black
                        }
                    }
            }
    }
}
