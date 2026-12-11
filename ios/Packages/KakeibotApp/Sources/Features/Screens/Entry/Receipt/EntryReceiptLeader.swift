import DesignSystem
import SwiftUI

struct EntryReceiptLeader: View {
    var body: some View {
        ViewThatFits(in: .horizontal) {
            EntryRuleShape()
                .stroke(
                    Palette.hint.opacity(.strong),
                    style: StrokeStyle(lineWidth: 1.2, lineCap: .round, dash: [0.1, 4])
                )
                .frame(minWidth: Self.minWidth, maxWidth: .infinity)

            Color.clear
                .frame(width: 0)
        }
        .frame(height: 2)
        .alignmentGuide(.firstTextBaseline) { dimensions in
            dimensions[.bottom] + 3
        }
    }
}

private extension EntryReceiptLeader {
    static let minWidth: CGFloat = 24
}
