import Core
import DesignSystem
import SwiftUI

struct WhatsNewLastYearScene: View {
    let step: Step

    var body: some View {
        Group {
            switch step {
            case .total:
                total

            case .categories:
                categories
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }
}

extension WhatsNewLastYearScene {
    enum Step: Hashable, Sendable {
        case total
        case categories
    }
}

private extension WhatsNewLastYearScene {
    struct Row: Hashable {
        let name: String
        let amount: Int
        let previousAmount: Int
    }
}

private extension WhatsNewLastYearScene {
    var total: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("去年の11月と比べる")
                .textFont(.caption2, weight: .semibold)
                .foregroundStyle(Palette.accentStrong)
                .fixedSize()

            AmountText(
                FeatureArtSample.monthExpense,
                type: .expense,
                font: .size(.title3, weight: .semibold)
            )

            changeText(-8200, size: .callout)
        }
    }

    var categories: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            ForEach(Self.rows, id: \.self) { row in
                label(row)
            }
        }
    }

    func label(_ row: Row) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            HStack(alignment: .firstTextBaseline) {
                Text(row.name)
                    .textFont(.caption2)
                    .foregroundStyle(Palette.text)

                Spacer(minLength: 4)

                changeText(row.amount - row.previousAmount, size: .caption)
            }

            bar(row.amount)
                .foregroundStyle(Palette.gold)

            bar(row.previousAmount)
                .foregroundStyle(Palette.accent.opacity(.muted))
        }
    }

    func changeText(
        _ change: Int,
        size: FontSize
    ) -> some View {
        Text(Yen.text(change, sign: .plus))
            .displayFont(size, weight: .semibold)
            .monospacedDigit()
            .foregroundStyle(ReviewView.changeColor(change, of: .expense))
    }

    func bar(_ amount: Int) -> some View {
        Capsule()
            .frame(
                width: Self.barWidth * CGFloat(amount) / CGFloat(Self.largest),
                height: 4
            )
    }
}

private extension WhatsNewLastYearScene {
    static let barWidth: CGFloat = 112

    static let rows = [
        Row(name: "趣味", amount: 12400, previousAmount: 25800),
        Row(name: "食費", amount: 48200, previousAmount: 39600),
        Row(name: "交通", amount: 15600, previousAmount: 11200)
    ]

    static let largest = rows
        .map { max($0.amount, $0.previousAmount) }
        .max() ?? 1
}
