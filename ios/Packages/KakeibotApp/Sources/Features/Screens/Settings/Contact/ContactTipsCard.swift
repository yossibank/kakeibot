import Core
import DesignSystem
import SwiftUI

struct ContactTipsCard: View {
    @Environment(\.themeStyle.corner) private var corner

    let tips: [String]

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.l))

        VStack(alignment: .leading, spacing: Spacing.s) {
            Label("先に試していただきたいこと", systemImage: "lightbulb.max")
                .textFont(.footnote, weight: .bold)
                .foregroundStyle(Palette.saturday)

            ForEach(tips, id: \.self) { tip in
                HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                    Circle()
                        .fill(Palette.saturday)
                        .frame(width: 4, height: 4)

                    Text(tip)
                        .textFont(.caption)
                        .foregroundStyle(Palette.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.saturday.opacity(.faint), in: shape)
        .overlay {
            shape
                .strokeBorder(Palette.saturday.opacity(.soft), lineWidth: 1)
        }
    }
}
