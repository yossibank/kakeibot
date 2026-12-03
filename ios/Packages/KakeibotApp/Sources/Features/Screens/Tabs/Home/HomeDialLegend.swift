import DesignSystem
import SwiftUI

struct HomeDialLegend: View {
    let used: Double
    let tint: Color

    var body: some View {
        HStack(spacing: 16) {
            item("使った", ratio: used) {
                Capsule()
                    .fill(tint)
                    .frame(width: 16, height: 4)
            }

            item("今日の目安") {
                Capsule()
                    .fill(Palette.text)
                    .frame(width: 2, height: 12)
            }
        }
        .textFont(.caption2)
        .foregroundStyle(Palette.subtext)
    }
}

private extension HomeDialLegend {
    func item(
        _ title: String,
        ratio: Double? = nil,
        @ViewBuilder mark: () -> some View
    ) -> some View {
        HStack(spacing: 4) {
            mark()

            Text(title)

            if let ratio {
                Text(Self.percent(ratio))
                    .monospacedDigit()
                    .foregroundStyle(Palette.accentStrong)
            }
        }
    }
}

private extension HomeDialLegend {
    static func percent(_ ratio: Double) -> String {
        "\(Int((min(max(ratio, 0), 1) * 100).rounded()))%"
    }
}

#Preview {
    HomeDialLegend(used: 0.52, tint: Palette.accent)
        .padding()
        .background(Palette.background)
}
