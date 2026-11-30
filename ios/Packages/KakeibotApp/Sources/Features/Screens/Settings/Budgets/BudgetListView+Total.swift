import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension BudgetListView {
    var totalCard: some View {
        Button {
            openDrawer(.total)
        } label: {
            VStack(spacing: 8) {
                VStack(spacing: 4) {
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
                        .padding(.horizontal, 24)
                        .padding(.top, 4)
                }

                if model.output.recurringExpense > 0 {
                    Label(recurringText, systemImage: "repeat")
                        .textFont(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(Palette.accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 16)
                        .padding(.top, 4)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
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
            HStack(spacing: 8) {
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
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Palette.panel, in: .capsule)
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }
}
