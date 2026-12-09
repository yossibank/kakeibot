import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension BudgetListView {
    var totalCard: some View {
        Button {
            openDrawer(.total)
        } label: {
            VStack(spacing: Spacing.s) {
                VStack(spacing: Spacing.xs) {
                    Text("月全体")
                        .textFont(.caption2)
                        .tracking(3)
                        .foregroundStyle(Palette.accent)

                    Text(periodText)
                        .textFont(.caption)
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                amountValue(model.output.totalAmount, size: .largeTitle, weight: .bold)
                    .editBadge()

                carryoverLine

                if let usage = model.output.usage(for: nil) {
                    usageLine(usage)
                        .padding(.horizontal, Spacing.xxl)
                        .padding(.top, Spacing.xs)
                }

                if model.output.recurringExpense > 0 {
                    Label(recurringText, systemImage: "repeat")
                        .textFont(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(Palette.accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, Spacing.l)
                        .padding(.top, Spacing.xs)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.xl)
            .card()
            .contentShape(.rect)
            .animation(.snappy, value: model.input.carryoverFrom)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    var carryoverLine: some View {
        if model.output.isCarryoverOn,
           let usage = model.output.usage(for: nil) {
            HStack(spacing: Spacing.s) {
                Text(usage.carryoverText)
                    .textFont(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Palette.subtext)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                if usage.carryover != 0 {
                    Button("0 に戻す") {
                        model.perform {
                            await $0.resetCarryover()
                        }
                    }
                    .textFont(.caption2, weight: .semibold)
                    .foregroundStyle(Palette.accentStrong)
                    .padding(.horizontal, Spacing.s)
                    .padding(.vertical, Spacing.xs)
                    .background(Palette.panel, in: .capsule)
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Spacing.l)
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }
}
