import DesignSystem
import SwiftUI

struct HomeProgressBar: View {
    let ratio: Double

    var body: some View {
        GeometryReader { proxy in
            let filled = proxy.size.width * min(max(ratio, 0), 1)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Palette.line.opacity(.medium))

                Capsule()
                    .fill(Palette.gold)
                    .frame(width: filled)
            }
        }
        .frame(height: 6)
    }
}
