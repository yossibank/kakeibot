import DesignSystem
import SwiftUI
import UIKit

struct NotificationDeniedBanner: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: "exclamationmark.triangle")
                .sansFont(.footnote)

            Text("通知が届かない状態です")
                .textFont(.footnote, weight: .semibold)

            Spacer(minLength: 0)

            Button {
                openSettings()
            } label: {
                HStack(spacing: Spacing.xxs) {
                    Text("許可する")
                        .textFont(.caption, weight: .semibold)

                    DisclosureMark(.link)
                }
                .padding(.horizontal, Spacing.m)
                .frame(minHeight: 30)
                .background(Palette.negative.opacity(.subtle), in: Capsule())
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(Palette.negative)
        .padding(.leading, Spacing.l)
        .padding(.trailing, Spacing.s)
        .padding(.vertical, Spacing.s)
        .background(Palette.negative.opacity(.faint), in: Capsule())
        .overlay {
            Capsule()
                .stroke(Palette.negative.opacity(.muted), lineWidth: 1)
        }
    }
}

private extension NotificationDeniedBanner {
    func openSettings() {
        let link = UIApplication.openNotificationSettingsURLString

        guard let url = URL(string: link) else {
            return
        }

        openURL(url)
    }
}
