import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct SettingsMenuSyncRow: View {
    let status: SyncStatus

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let title = status.troubleTitle {
                SettingsMenuRow(
                    "同期と共有",
                    systemImage: "icloud",
                    tint: nil,
                    trailingImage: "chevron.right",
                    accessory: troubleValue(title)
                )
            } else {
                SettingsMenuRow(
                    "同期と共有",
                    systemImage: "icloud",
                    tint: nil,
                    trailingImage: "chevron.right",
                    accessory: SettingsMenuRowText(
                        value: status.isEnabled ? "オン" : "オフ",
                        shortValue: nil
                    )
                )
            }

            if let message = status.troubleMessage {
                HStack(spacing: Spacing.m) {
                    Color.clear
                        .frame(width: 22, height: 0)

                    Text(message)
                        .textFont(.caption)
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.bottom, Spacing.m)
            }
        }
    }
}

private extension SettingsMenuSyncRow {
    var troubleDot: some View {
        Circle()
            .fill(Palette.caution)
            .frame(width: 9, height: 9)
    }

    func troubleValue(_ title: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.xs) {
                troubleDot

                Text(title)
                    .textFont(.footnote)
                    .lineLimit(1)
                    .fixedSize()
            }

            troubleDot
        }
        .foregroundStyle(Palette.caution)
    }
}
