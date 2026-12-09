import DesignSystem
import SwiftUI

struct AssetsBalanceMonthLine: View {
    let months: [Int]
    let shown: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(months.indices, id: \.self) { index in
                Text("\(months[index])月")
                    .textFont(size: .micro, weight: .medium)
                    .foregroundStyle(index == shown ? Palette.accentStrong : Palette.hint)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.vertical, Spacing.xxs)
                    .frame(maxWidth: .infinity)
            }
        }
        .background {
            GeometryReader { proxy in
                let step = proxy.size.width / CGFloat(max(months.count, 1))

                Capsule()
                    .fill(Palette.lit.opacity(.subtle))
                    .frame(width: Self.pillWidth)
                    .position(x: (CGFloat(shown) + 0.5) * step, y: proxy.size.height / 2)
            }
        }
        .animation(.snappy, value: shown)
    }
}

private extension AssetsBalanceMonthLine {
    static let pillWidth: CGFloat = 36
}

#Preview {
    AssetsBalanceMonthLine(months: [5, 6, 7, 8, 9, 10], shown: 3)
        .padding()
        .background(Palette.background)
}
