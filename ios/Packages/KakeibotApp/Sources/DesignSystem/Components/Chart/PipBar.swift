import SwiftUI

public struct PipBar: View {
    let filled: Int
    let count: Int
    let tint: Color

    public init(
        filled: Int,
        count: Int = 10,
        tint: Color = Palette.accent
    ) {
        self.filled = filled
        self.count = count
        self.tint = tint
    }

    public var body: some View {
        HStack(spacing: Self.gap) {
            ForEach(0..<count, id: \.self) { index in
                if index < filled {
                    shape
                        .fill(tint)
                } else {
                    shape
                        .strokeBorder(tint.opacity(.medium), lineWidth: 1)
                }
            }
        }
        .frame(height: Self.height)
        .animation(.snappy, value: filled)
    }
}

private extension PipBar {
    static let gap: CGFloat = 4
    static let height: CGFloat = 8

    var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 2)
    }
}

#Preview {
    VStack(spacing: 16) {
        PipBar(filled: 9)
        PipBar(filled: 5)
        PipBar(filled: 1, tint: Palette.rose)
    }
    .padding()
    .background(Palette.background)
}
