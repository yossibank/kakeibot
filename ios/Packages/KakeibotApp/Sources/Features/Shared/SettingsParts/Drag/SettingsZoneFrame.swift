import Core
import DesignSystem
import SwiftUI

struct SettingsZoneFrame: View {
    @Environment(\.themeStyle.corner) private var corner

    let color: Color
    let fill: Color

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.l))

        shape
            .fill(Palette.backgroundBottom.opacity(.strong))
            .overlay {
                shape
                    .fill(fill)
            }
            .overlay {
                shape
                    .stroke(color.opacity(.medium), style: .dashed)
            }
    }
}
