import Core
import DesignSystem
import SwiftUI

struct ContactDeviceNote: View {
    @Environment(\.themeStyle.corner) private var corner

    let parts: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("次の情報も一緒に送信します")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)

            HStack(spacing: Spacing.xs) {
                ForEach(Array(parts.enumerated()), id: \.offset) { index, part in
                    Label {
                        Text(part)
                    } icon: {
                        if index == 0 {
                            Image(systemName: "iphone")
                                .foregroundStyle(Palette.accent)
                        }
                    }
                    .labelStyle(.titleAndIcon)
                    .textFont(.caption)
                    .foregroundStyle(Palette.text)
                    .padding(.horizontal, Spacing.s)
                    .padding(.vertical, Spacing.xs)
                    .background(Palette.field, in: .rect(cornerRadius: corner.radius(Radius.s)))
                    .overlay {
                        RoundedRectangle(cornerRadius: corner.radius(Radius.s))
                            .strokeBorder(Palette.outline, lineWidth: 0.5)
                    }
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
        }
        .padding(Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.cardTint, in: .rect(cornerRadius: corner.radius(Radius.l)))
    }
}
