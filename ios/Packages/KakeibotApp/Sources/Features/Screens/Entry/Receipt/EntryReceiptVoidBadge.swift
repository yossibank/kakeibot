import Core
import DesignSystem
import SwiftUI

struct EntryReceiptVoidBadge: View {
    @Environment(\.themeStyle.corner) private var corner

    var body: some View {
        Text("取消")
            .displayFont(.headline, weight: .bold)
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(Palette.rose)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .overlay {
                RoundedRectangle(cornerRadius: corner.radius(4))
                    .stroke(Palette.rose, lineWidth: 2)
            }
            .rotationEffect(.degrees(Self.tilt))
            .opacity(Emphasis.strong.rawValue)
    }
}

private extension EntryReceiptVoidBadge {
    static let tilt: Double = -10
}
