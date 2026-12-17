import SwiftUI

private struct FreshGlow: View {
    @State private var sweep: CGFloat = 0

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.l)

        shape
            .fill(Self.band)
            .overlay {
                GeometryReader { proxy in
                    let width = proxy.size.width

                    Self.shine
                        .frame(width: width * Self.shineWidth)
                        .offset(x: width * (sweep * (1 + Self.shineWidth) - Self.shineWidth))
                }
            }
            .clipShape(shape)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(Self.sweepMotion) {
                    sweep = 1
                }
            }
    }
}

private extension FreshGlow {
    static let shineWidth: CGFloat = 0.4

    static let sweepMotion: Animation = .easeInOut(duration: 1.6)
        .delay(0.4)
        .repeatCount(2, autoreverses: false)

    static let band = LinearGradient(
        stops: [
            .init(color: Palette.freshAmber.opacity(.subtle), location: 0),
            .init(color: Palette.freshAmber.opacity(.faint), location: 0.45),
            .init(color: Palette.freshAmber.opacity(0), location: 0.75)
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let shine = LinearGradient(
        colors: [
            Palette.freshAmber.opacity(0),
            Palette.freshAmber.opacity(.soft),
            Palette.freshAmber.opacity(0)
        ],
        startPoint: .leading,
        endPoint: .trailing
    )
}

public extension View {
    func freshGlow(_ isOn: Bool) -> some View {
        background {
            if isOn {
                FreshGlow()
                    .padding(.horizontal, -Spacing.s)
            }
        }
    }
}
