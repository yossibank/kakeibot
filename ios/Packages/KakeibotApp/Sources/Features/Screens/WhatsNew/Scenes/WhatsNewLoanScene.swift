import Core
import DesignSystem
import SwiftUI

struct WhatsNewLoanScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .last:
            finalAmount

        case .total:
            total

        case .count:
            countRow
                .whatsNewTapped()
        }
    }
}

extension WhatsNewLoanScene {
    enum Step: Hashable, Sendable {
        case count
        case last
        case total
    }
}

private extension WhatsNewLoanScene {
    var countRow: some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: "number")
                .foregroundStyle(Palette.accent)

            Text("回数")
                .foregroundStyle(Palette.text)

            Spacer(minLength: 4)

            Text("\(Self.count - 1) 回")
                .foregroundStyle(Palette.subtext)
        }
        .textFont(size: .caption, weight: .semibold)
        .padding(.horizontal, Spacing.m)
        .frame(height: 40)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var finalAmount: some View {
        VStack(spacing: Spacing.s) {
            Text("\(Self.count) 回")
                .displayFont(.headline, weight: .bold)
                .foregroundStyle(Palette.accentStrong)

            HStack {
                Text("最後の回")
                    .foregroundStyle(Palette.subtext)

                Spacer(minLength: 4)

                AmountText(
                    Self.lastAmount,
                    font: .size(.caption, weight: .semibold),
                    color: Palette.text
                )
            }
            .textFont(size: .caption, weight: .semibold)
        }
        .monospacedDigit()
        .padding(Spacing.m)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var total: some View {
        let sum = Self.amount * (Self.count - 1) + Self.lastAmount

        return VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("返す総額")
                .textFont(size: .caption)
                .foregroundStyle(Palette.subtext)

            AmountText(sum, font: .size(.body, weight: .bold), color: Palette.accentStrong)

            Text("終わり 2029年10月")
                .textFont(size: .caption, weight: .semibold)
                .foregroundStyle(Palette.text)
        }
        .monospacedDigit()
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.m)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }
}

private extension WhatsNewLoanScene {
    static let count = 36
    static let amount = 50000
    static let lastAmount = 12300
}
