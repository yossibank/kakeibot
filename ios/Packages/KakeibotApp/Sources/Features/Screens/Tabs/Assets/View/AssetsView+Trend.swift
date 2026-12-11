import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension AssetsView {
    var trendContent: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            if model.output.showsNetWorth {
                netWorthRow
            }

            AssetsBalanceChart(
                months: model.output.monthTotals,
                showsNetWorth: model.output.showsNetWorth,
                selected: model.output.trendIndex
            ) { month in
                model.state.fields.trendMonth = month
            }
        }
    }
}

private extension AssetsView {
    var netWorthRow: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                    Text("純資産")
                        .textFont(.caption)
                        .foregroundStyle(Palette.text)
                        .fixedSize()

                    Text("投資と借入を含む")
                        .textFont(.caption2)
                        .foregroundStyle(Palette.hint)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                AmountText(
                    model.output.holdings.netWorth,
                    font: .size(.title, weight: .bold),
                    color: Palette.signed(model.output.holdings.netWorth)
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)

                if let netWorthChange {
                    Text("先月末より \(Yen.text(netWorthChange, sign: .plus))")
                        .textFont(.caption)
                        .monospacedDigit()
                        .foregroundStyle(Palette.signed(netWorthChange, otherwise: Palette.accent))
                }
            }

            if !model.output.owedSections.isEmpty {
                netWorthShares
            }
        }
        .padding(Spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Palette.lit.opacity(.faint),
            in: .rect(cornerRadius: corner.radius(Radius.l))
        )
    }

    var netWorthShares: some View {
        VStack(spacing: Spacing.s) {
            SplitBar(
                model.output.sections.ownedShare,
                leading: Palette.accent,
                trailing: Palette.negative.opacity(.medium)
            )

            HStack {
                share("資産", amount: model.output.ownedSections.total, color: Palette.accent)

                Spacer(minLength: 8)

                share(
                    "負債",
                    amount: -model.output.owedSections.total,
                    color: Palette.negative.opacity(.medium)
                )
            }
        }
    }

    func share(
        _ title: String,
        amount: Int,
        color: Color
    ) -> some View {
        HStack(spacing: Spacing.xs) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)

            Text("\(title) \(Yen.text(amount))")
                .textFont(.caption2)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}

private extension AssetsView {
    var netWorthChange: Int? {
        let totals = model.output.monthTotals

        guard totals.count > 1 else {
            return nil
        }

        return totals[totals.count - 1].netWorth - totals[totals.count - 2].netWorth
    }
}
