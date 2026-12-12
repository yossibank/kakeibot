import SwiftUI

public struct RefundTag: View {
    let text: String
    let isPending: Bool

    public init(
        _ text: String,
        isPending: Bool
    ) {
        self.text = text
        self.isPending = isPending
    }

    public var body: some View {
        let color = isPending ? Palette.accent : Palette.subtext
        let stroke = isPending ? Palette.accent.opacity(.strong) : Palette.outline

        Text(text)
            .textFont(.caption2, weight: .semibold)
            .monospacedDigit()
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, Spacing.s)
            .padding(.vertical, Spacing.xxs)
            .overlay {
                Capsule()
                    .strokeBorder(
                        stroke,
                        style: StrokeStyle(lineWidth: 1, dash: isPending ? [3, 3] : [])
                    )
            }
    }
}

#Preview {
    VStack(spacing: Spacing.m) {
        RefundTag("あと ¥15,000 戻る", isPending: true)
        RefundTag("10/15 に戻った", isPending: false)
    }
    .padding()
    .background(Palette.background)
}
