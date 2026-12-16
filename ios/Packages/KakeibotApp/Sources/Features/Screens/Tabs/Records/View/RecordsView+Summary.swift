import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension RecordsView {
    var summary: some View {
        totals(
            expense: model.output.expenseTotal,
            income: model.output.incomeTotal,
            showsRatio: true
        )
        .padding(.horizontal, Spacing.l)
        .padding(.vertical, Spacing.m)
        .card()
    }

    func searchSummary(_ summary: RecordsModel.SearchSummary) -> some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            HStack {
                Text("\(summary.count) 件")
                    .textFont(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(Palette.accentStrong)

                selectButton

                Spacer()

                Text(PeriodText.range(summary.range, today: model.input.today))
                    .textFont(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Palette.subtext)
            }

            totals(
                expense: summary.expenseTotal,
                income: summary.incomeTotal,
                showsRatio: false
            )
        }
        .padding(.horizontal, Spacing.l)
        .padding(.vertical, Spacing.m)
        .card()
    }
}

private extension RecordsView {
    var totalDivider: some View {
        Rectangle()
            .fill(Palette.hairline)
            .frame(width: 1)
            .frame(maxHeight: .infinity)
    }

    func totals(
        expense: Int,
        income: Int,
        showsRatio: Bool
    ) -> some View {
        VStack(spacing: Spacing.s) {
            ViewThatFits(in: .horizontal) {
                totalsRow(expense: expense, income: income, isStacked: false)
                totalsRow(expense: expense, income: income, isStacked: true)
            }

            if showsRatio, income > 0 {
                spentRatio(expense: expense, income: income)
            }

            Hairline(thickness: 1)

            balanceRow(income - expense)
        }
    }

    func spentRatio(
        expense: Int,
        income: Int
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            RatioBar(Double(expense) / Double(income), tint: Palette.accent)

            Text("収入の \(Percent.floor(expense, of: income))% を使いました")
                .textFont(.caption2)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, Spacing.xxs)
    }

    func balanceRow(_ balance: Int) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(ReviewText.balanceTitle(balance))
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
                .fixedSize()

            Spacer(minLength: 8)

            AmountText(
                balance,
                font: .size(.subheadline, weight: .semibold),
                sign: .plus,
                color: ReviewText.balanceColor(balance)
            )
            .lineLimit(1)
            .minimumScaleFactor(0.8)
        }
    }

    func totalsRow(
        expense: Int,
        income: Int,
        isStacked: Bool
    ) -> some View {
        HStack(spacing: Spacing.m) {
            total("支出", amount: expense, type: .expense, isStacked: isStacked)

            totalDivider

            total("収入", amount: income, type: .income, isStacked: isStacked)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    func total(
        _ title: String,
        amount: Int,
        type: Entry.Kind,
        isStacked: Bool
    ) -> some View {
        let layout = isStacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xxs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.s))

        return layout {
            Text(title)
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .fixedSize()

            AmountText(amount, type: type, font: .size(.callout))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
