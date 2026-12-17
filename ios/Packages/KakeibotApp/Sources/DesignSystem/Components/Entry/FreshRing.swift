import Core
import SwiftUI

struct FreshRing: View {
    @Environment(\.themeStyle.corner) private var corner

    let size: CGFloat

    var body: some View {
        let ringSize = size + Spacing.xs * 2

        RoundedRectangle(cornerRadius: corner.radius(ringSize * 0.3), style: .continuous)
            .strokeBorder(Self.gradient, lineWidth: 2)
            .padding(-Spacing.xs)
            .overlay(alignment: .bottom) {
                badge
                    .offset(y: 10)
            }
            .allowsHitTesting(false)
    }
}

private extension FreshRing {
    var badge: some View {
        Text("NEW")
            .font(.system(size: 8, weight: .heavy))
            .tracking(0.6)
            .foregroundStyle(Color.white)
            .padding(.horizontal, Spacing.xs)
            .padding(.vertical, 1)
            .background(
                LinearGradient(
                    colors: [Palette.freshAmber, Palette.freshOrange],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: Capsule()
            )
            .overlay {
                Capsule()
                    .strokeBorder(Palette.cardTop, lineWidth: 1.5)
            }
            .fixedSize()
    }
}

private extension FreshRing {
    static let gradient = AngularGradient(
        colors: [Palette.freshAmber, Palette.freshOrange, Palette.freshPink, Palette.freshAmber],
        center: .center,
        startAngle: .degrees(200),
        endAngle: .degrees(560)
    )
}
