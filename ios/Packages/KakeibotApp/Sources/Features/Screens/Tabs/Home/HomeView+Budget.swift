import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension HomeView {
    var dialCard: some View {
        VStack(spacing: Spacing.l) {
            dialGauge

            dialLinks

            dialStats
        }
        .padding(Spacing.l)
        .padding(.top, Spacing.xs)
        .card()
    }
}

private extension HomeView {
    var dialGauge: some View {
        ZStack(alignment: .bottom) {
            HalfDial(
                progress: dialProgress,
                tint: dialTint,
                reserved: dialReserved,
                reservedTint: dialReservedTint,
                days: dialDays,
                passedDays: dialPassedDays
            )

            VStack(spacing: Spacing.xxs) {
                Text(dialTitle)
                    .textFont(.caption2)
                    .tracking(4)
                    .foregroundStyle(Palette.accent)

                Text(dialAmount)
                    .displayFont(.display, weight: .bold)
                    .monospacedDigit()
                    .foregroundStyle(dialAmountColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText())
            }
            .padding(.horizontal, 32)
        }
        .frame(maxWidth: Self.dialWidth)
        .animation(.snappy, value: model.output.budgetUsage)
    }

    var dialLinks: some View {
        VStack(spacing: Spacing.xs) {
            if let free = freeAmount {
                HStack(spacing: Spacing.xs) {
                    Text(free >= 0 ? "固定費を払うと残り" : "固定費を払うと不足")

                    Text(Yen.text(abs(free)))
                        .monospacedDigit()
                }
                .textFont(.caption, weight: .semibold)
                .foregroundStyle(Palette.signed(free))
            }

            budgetLink

            if hasRecurringRow {
                recurringLink
            }
        }
    }

    @ViewBuilder
    var budgetLink: some View {
        if let usage = model.output.budgetUsage {
            VStack(spacing: Spacing.xs) {
                if !model.input.list.isFailed,
                   let warning = usage.warningText {
                    Text(warning)
                        .textFont(.caption, weight: .semibold)
                        .foregroundStyle(usage.tint)
                }

                Button {
                    onAction(.openSetup(.budget))
                } label: {
                    HStack(spacing: Spacing.xs) {
                        Text(usage.budgetText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)

                        DisclosureMark(.link)
                    }
                    .textFont(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Palette.subtext)
                    .padding(.vertical, Spacing.xs)
                    .tapArea(budgetLinkTapOutsets)
                }
                .buttonStyle(.plain)
            }
        } else {
            Button {
                onAction(.openSetup(.budget))
            } label: {
                HStack(spacing: Spacing.xs) {
                    Text("予算を決めると、あといくら使えるかが出ます")

                    DisclosureMark(.link)
                }
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
                .frame(minHeight: 32)
                .tapArea(budgetHintTapOutsets)
            }
            .buttonStyle(.plain)
        }
    }

    var recurringLink: some View {
        Button {
            onAction(.openRecurrings)
        } label: {
            VStack(spacing: Spacing.s) {
                ViewThatFits(in: .horizontal) {
                    recurringLabel(recurringText(title: "今月の固定費"))

                    recurringLabel(recurringText(title: "固定費"))
                        .minimumScaleFactor(0.8)
                }

                RatioBar(model.output.paidRecurringRatio, tint: Palette.accent)

                HStack {
                    Text("払った \(Yen.text(model.output.paidRecurringExpense))")

                    Spacer(minLength: Spacing.s)

                    Text("これから \(Yen.text(model.output.upcomingRecurringExpense))")
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }
            .textFont(.caption2)
            .monospacedDigit()
            .foregroundStyle(Palette.subtext)
            .frame(maxWidth: Self.dialWidth)
            .padding(.vertical, Spacing.xs)
            .tapArea(Self.recurringLinkTapOutsets)
        }
        .buttonStyle(.plain)
    }

    var dialStats: some View {
        HStack(spacing: 0) {
            stat(
                "今日の支出",
                amount: model.output.todayExpense,
                type: .expense
            )

            divider

            stat(
                model.output.middleTitle,
                amount: model.output.middleAmount,
                type: .expense
            )

            divider

            stat(
                "今月の収入",
                amount: model.output.monthIncome,
                type: .income
            )
        }
        .sharesTextScale(id: statAmounts)
        .padding(.top, Spacing.m)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Palette.accent.opacity(.soft))
                .frame(height: 1)
        }
    }

    var divider: some View {
        Rectangle()
            .fill(Palette.accent.opacity(.soft))
            .frame(width: 1, height: 32)
    }

    func recurringLabel(_ text: String) -> some View {
        HStack(spacing: Spacing.xs) {
            Label(text, systemImage: "repeat")
                .lineLimit(1)

            DisclosureMark(.link)
        }
    }

    func stat(
        _ title: String,
        amount: Int,
        type: Entry.Kind
    ) -> some View {
        VStack(spacing: Spacing.xxs) {
            Text(title)
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)

            Group {
                if model.input.list.isFailed {
                    Text(Self.unknownAmount)
                        .foregroundStyle(Palette.subtext)
                } else {
                    AmountText(amount, type: type, font: .size(.callout))
                }
            }
            .displayFont(.callout)
            .sharedTextScale(floor: 0.5)
            .minimumScaleFactor(0.5)
        }
        .padding(.horizontal, Spacing.xs)
        .frame(maxWidth: .infinity)
    }
}

private extension HomeView {
    static let unknownAmount = "—"
    static let dialWidth: CGFloat = 290

    static let recurringLinkTapOutsets = EdgeInsets(
        top: 2,
        leading: 10,
        bottom: 10,
        trailing: 10
    )

    var hasRecurringRow: Bool {
        model.output.recurringExpense > 0
    }

    var budgetLinkTapOutsets: EdgeInsets {
        EdgeInsets(
            top: 10,
            leading: 10,
            bottom: hasRecurringRow ? 2 : 10,
            trailing: 10
        )
    }

    var budgetHintTapOutsets: EdgeInsets {
        EdgeInsets(
            top: 6,
            leading: 0,
            bottom: hasRecurringRow ? 2 : 6,
            trailing: 0
        )
    }

    var dialTitle: String {
        model.output.budgetUsage?.remainingTitle ?? "今月の支出"
    }

    var dialAmount: String {
        guard !model.input.list.isFailed else {
            return Self.unknownAmount
        }

        guard let usage = model.output.budgetUsage else {
            return Yen.text(model.output.monthExpense)
        }

        return usage.remainingAmountText
    }

    var dialProgress: Double? {
        model.input.list.isFailed ? nil : model.output.budgetUsage?.progress
    }

    var dialAmountColor: Color {
        guard !model.input.list.isFailed else {
            return Palette.subtext
        }

        return model.output.budgetUsage?.amountTint ?? Palette.accentStrong
    }

    var statAmounts: [Int] {
        [model.output.todayExpense, model.output.middleAmount, model.output.monthIncome]
    }

    var freeAmount: Int? {
        guard let usage = model.output.budgetUsage,
              !usage.isOver,
              !model.input.list.isFailed,
              model.output.upcomingRecurringExpense > 0 else {
            return nil
        }

        return usage.remaining - model.output.upcomingRecurringExpense
    }

    var dialReserved: Double {
        guard let usage = model.output.budgetUsage,
              usage.budget > 0,
              freeAmount != nil else {
            return 0
        }

        return Double(model.output.upcomingRecurringExpense) / Double(usage.budget)
    }

    var dialReservedTint: Color? {
        guard let free = freeAmount,
              free < 0 else {
            return nil
        }

        return Palette.negative
    }

    var dialDays: Int {
        let period = model.output.period
        return period.lowerBound.days(until: period.upperBound) + 1
    }

    var dialPassedDays: Int? {
        guard model.output.budgetUsage != nil,
              !model.input.list.isFailed else {
            return nil
        }

        return model.output.period.lowerBound.days(until: model.input.today) + 1
    }

    var dialTint: Color {
        model.output.budgetUsage?.tint ?? Palette.accent
    }

    func recurringText(title: String) -> String {
        "\(title) \(Yen.text(model.output.recurringExpense))"
    }
}
