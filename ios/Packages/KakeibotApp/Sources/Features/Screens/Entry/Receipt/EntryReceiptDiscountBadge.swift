import Core
import DesignSystem
import SwiftUI

struct EntryReceiptDiscountBadge: View {
    @Environment(\.themeStyle.corner) private var corner

    var body: some View {
        Text("値引")
            .textFont(.caption2, weight: .bold)
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(Palette.stickerInk)
            .padding(.horizontal, Spacing.xs)
            .padding(.vertical, 1)
            .background(Palette.sticker, in: .rect(cornerRadius: corner.radius(Radius.xs)))
            .rotationEffect(.degrees(Self.tilt))
    }
}

private extension EntryReceiptDiscountBadge {
    static let tilt: Double = -6
}
