import SwiftUI

public struct RatioBar: View {
    let progress: Double
    let tint: Color
    let height: CGFloat

    public init(
        _ progress: Double,
        tint: Color,
        height: CGFloat = RatioBar.standardHeight
    ) {
        self.progress = progress
        self.tint = tint
        self.height = height
    }

    public var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Palette.line)

                Capsule()
                    .fill(Self.fill(of: tint))
                    .frame(width: fillWidth(in: proxy.size.width))
            }
        }
        .frame(height: height)
        .animation(.snappy, value: progress)
    }
}

public extension RatioBar {
    static let standardHeight: CGFloat = 6

    static var sheen: LinearGradient {
        LinearGradient(
            colors: [Color.white.opacity(.muted), Color.white.opacity(0)],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    static func fill(of tint: Color) -> LinearGradient {
        LinearGradient(
            colors: [tint.opacity(.medium), tint.opacity(.strong)],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

private extension RatioBar {
    var clamped: Double {
        min(max(progress, 0), 1)
    }

    func fillWidth(in width: CGFloat) -> CGFloat {
        clamped > 0 ? max(width * clamped, height) : 0
    }
}
