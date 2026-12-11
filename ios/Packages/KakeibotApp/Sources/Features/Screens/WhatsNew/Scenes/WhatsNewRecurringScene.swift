import Core
import DesignSystem
import SwiftUI

struct WhatsNewRecurringScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .tabs:
            tabs
                .whatsNewTapped()

        case .list:
            list

        case .row:
            row
                .whatsNewTapped()
        }
    }
}

extension WhatsNewRecurringScene {
    enum Step: Hashable, Sendable {
        case row
        case tabs
        case list
    }
}

private extension WhatsNewRecurringScene {
    struct Income {
        let name: String
        let amount: Int
        let day: String
    }
}

private extension WhatsNewRecurringScene {
    var row: some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: "repeat")
                .foregroundStyle(Palette.accent)

            Text("固定費")
                .foregroundStyle(Palette.text)

            Spacer(minLength: 4)

            Image(systemName: "chevron.right")
                .foregroundStyle(Palette.hint)
        }
        .textFont(size: .caption, weight: .semibold)
        .padding(.horizontal, Spacing.m)
        .frame(height: 40)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var tabs: some View {
        HStack(spacing: 0) {
            ForEach(Self.kinds, id: \.self) { kind in
                let isSelected = kind == "収入"

                Text(kind)
                    .textFont(size: .caption, weight: isSelected ? .semibold : .regular)
                    .foregroundStyle(isSelected ? Palette.accentStrong : Palette.subtext)
                    .frame(maxWidth: .infinity)
                    .frame(height: 26)
                    .background(Palette.card.opacity(isSelected ? 1 : 0), in: .capsule)
            }
        }
        .padding(Spacing.xxs)
        .background(Palette.lit.opacity(.subtle), in: .capsule)
        .padding(.horizontal, Spacing.s)
    }

    var list: some View {
        VStack(spacing: Spacing.s) {
            ForEach(Self.incomes, id: \.name) { income in
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    HStack {
                        Text(income.name)
                            .foregroundStyle(Palette.text)

                        Spacer(minLength: 4)

                        AmountText(
                            income.amount,
                            font: .size(.caption, weight: .semibold),
                            color: Palette.accentStrong
                        )
                    }
                    .textFont(size: .caption, weight: .semibold)

                    Text(income.day)
                        .textFont(size: .micro)
                        .foregroundStyle(Palette.subtext)
                }
                .padding(Spacing.s)
                .card(cornerRadius: Radius.s)
            }
        }
        .padding(.horizontal, Spacing.s)
    }
}

private extension WhatsNewRecurringScene {
    static let kinds = ["支出", "収入", "振替"]

    static let incomes = [
        Income(name: "給料", amount: 250_000, day: "毎月 25 日"),
        Income(name: "副業", amount: 30000, day: "毎月 10 日")
    ]
}
