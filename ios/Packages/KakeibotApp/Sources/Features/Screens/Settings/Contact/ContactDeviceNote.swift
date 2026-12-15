import DesignSystem
import SwiftUI

struct ContactDeviceNote: View {
    let text: String

    var body: some View {
        HStack(spacing: Spacing.s) {
            Label(text, systemImage: "iphone")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
                .padding(.horizontal, Spacing.s)
                .padding(.vertical, Spacing.xs)
                .background(Palette.cardTint, in: .rect(cornerRadius: Radius.s))

            Text("もいっしょに送ります")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }
}
