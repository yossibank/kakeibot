import SwiftUI

public struct PageDots: View {
    let count: Int
    let current: Int

    public init(
        count: Int,
        current: Int
    ) {
        self.count = count
        self.current = current
    }

    public var body: some View {
        let opacity: Double = count > 1 ? 1 : 0

        HStack(spacing: Spacing.s) {
            ForEach(0..<count, id: \.self) { index in
                let isCurrent = index == current
                let fill = isCurrent ? Palette.accent : Palette.line
                let width: CGFloat = isCurrent ? 16 : 6

                Capsule()
                    .fill(fill)
                    .frame(width: width, height: 6)
            }
        }
        .animation(.easeOut(duration: 0.2), value: current)
        .opacity(opacity)
    }
}

#Preview {
    VStack(spacing: Spacing.l) {
        PageDots(count: 2, current: 0)
        PageDots(count: 3, current: 2)
    }
    .padding()
    .background(Palette.background)
}
