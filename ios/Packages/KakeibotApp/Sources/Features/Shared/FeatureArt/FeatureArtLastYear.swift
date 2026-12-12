import Core
import DesignSystem
import SwiftUI

struct FeatureArtLastYear: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            HStack(alignment: .firstTextBaseline) {
                Text("去年の10月と比べる")
                    .textFont(.caption2, weight: .semibold)
                    .foregroundStyle(Palette.accentStrong)

                Spacer(minLength: 4)

                Text("薄い棒が去年")
                    .textFont(.caption2)
                    .foregroundStyle(Palette.subtext)
            }

            ForEach(Self.rows, id: \.self) { row in
                label(row)
            }
        }
        .padding(Spacing.m)
        .frame(width: 264)
        .card(cornerRadius: Radius.m)
    }
}

private extension FeatureArtLastYear {
    struct Row: Hashable {
        let name: String
        let amount: Int
        let previousAmount: Int
    }
}

private extension FeatureArtLastYear {
    func label(_ row: Row) -> some View {
        let change = row.amount - row.previousAmount

        return VStack(alignment: .leading, spacing: Spacing.xxs) {
            HStack(alignment: .firstTextBaseline) {
                Text(row.name)
                    .textFont(.caption2)
                    .foregroundStyle(Palette.text)

                Spacer(minLength: 4)

                Text(Yen.text(change, sign: .plus))
                    .displayFont(.caption, weight: .semibold)
                    .monospacedDigit()
                    .foregroundStyle(ReviewView.changeColor(change, of: .expense))
            }

            bar(row.amount)
                .foregroundStyle(Palette.gold)

            bar(row.previousAmount)
                .foregroundStyle(Palette.accent.opacity(.muted))
        }
    }

    func bar(_ amount: Int) -> some View {
        Capsule()
            .frame(
                width: Self.barWidth * CGFloat(amount) / CGFloat(Self.largest),
                height: Self.barHeight
            )
    }
}

private extension FeatureArtLastYear {
    static let barWidth: CGFloat = 240
    static let barHeight: CGFloat = 5

    static let rows = [
        Row(name: "食費", amount: 48200, previousAmount: 39600),
        Row(name: "趣味", amount: 12400, previousAmount: 19800),
        Row(name: "交通", amount: 15600, previousAmount: 11200)
    ]

    static let largest = rows
        .map { max($0.amount, $0.previousAmount) }
        .max() ?? 1
}
