import Core
import DesignSystem
import SwiftUI

struct WhatsNewMove {
    let day: String
    let name: String
    let amount: Int
}

extension WhatsNewMove {
    static let onHand = 182_400

    static let samples = [
        WhatsNewMove(day: "11/25", name: "給料", amount: 248_000),
        WhatsNewMove(day: "11/27", name: "カード", amount: -32400),
        WhatsNewMove(day: "11/30", name: "家賃", amount: -85000)
    ]

    static var income: Int {
        samples.map(\.amount).filter { $0 > 0 }.reduce(0, +)
    }

    static var expense: Int {
        samples.map(\.amount).filter { $0 < 0 }.reduce(0, +)
    }

    static var outlook: Int {
        onHand + income + expense
    }
}

struct WhatsNewMoveList: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title)
                .textFont(size: .micro, weight: .semibold)
                .tracking(1)
                .foregroundStyle(Palette.accent)

            ForEach(WhatsNewMove.samples, id: \.day) { move in
                row(move)
            }
        }
        .monospacedDigit()
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }
}

private extension WhatsNewMoveList {
    func row(_ move: WhatsNewMove) -> some View {
        let color = move.amount > 0 ? Palette.accentStrong : Palette.text

        return HStack(spacing: Spacing.xs) {
            Text(move.day)
                .foregroundStyle(Palette.subtext)

            Text(move.name)
                .foregroundStyle(Palette.text)

            Spacer(minLength: 2)

            AmountText(move.amount, font: .size(.micro, weight: .semibold), color: color)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .textFont(size: .micro, weight: .semibold)
        .frame(height: 20)
    }
}
