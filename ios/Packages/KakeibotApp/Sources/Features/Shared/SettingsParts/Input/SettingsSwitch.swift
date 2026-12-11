import Core
import DesignSystem
import SwiftUI

struct SettingsSwitch: View {
    @Environment(\.themeStyle.corner) private var corner

    let title: String
    let detail: String
    let systemImage: String
    let isOn: Bool
    let change: (Bool) -> Void

    var body: some View {
        GoldSwitch(
            isOn: binding,
            systemImage: systemImage,
            insets: EdgeInsets(
                top: Spacing.s,
                leading: Spacing.l,
                bottom: Spacing.s,
                trailing: Spacing.l
            )
        ) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title)
                    .textFont(.subheadline)
                    .foregroundStyle(Palette.text)

                Text(detail)
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
            }
        }
        .background(Palette.field, in: .rect(cornerRadius: corner.radius(Radius.l)))
    }
}

private extension SettingsSwitch {
    var binding: Binding<Bool> {
        Binding {
            isOn
        } set: { value in
            change(value)
        }
    }
}
