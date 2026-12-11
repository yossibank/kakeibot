import Core
import SwiftUI

public struct BudgetUsageBar: View {
    let usage: BudgetUsage

    public init(_ usage: BudgetUsage) {
        self.usage = usage
    }

    public var body: some View {
        if usage.isOver, usage.spent > 0 {
            over
        } else {
            RatioBar(usage.progress, tint: usage.tint)
        }
    }
}

private extension BudgetUsageBar {
    var over: some View {
        GeometryReader { proxy in
            HStack(spacing: Spacing.xxs) {
                Rectangle()
                    .fill(RatioBar.fill(of: Palette.accent))
                    .frame(width: proxy.size.width * budgetRatio)

                Rectangle()
                    .fill(RatioBar.fill(of: Palette.negative))
            }
            .clipShape(Capsule())
        }
        .frame(height: RatioBar.standardHeight)
    }
}

private extension BudgetUsageBar {
    var budgetRatio: Double {
        max(Double(usage.budget), 0) / Double(usage.spent)
    }
}
