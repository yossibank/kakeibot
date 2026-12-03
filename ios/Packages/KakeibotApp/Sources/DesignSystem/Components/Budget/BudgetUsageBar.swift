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
            HStack(spacing: 2) {
                Rectangle()
                    .fill(Palette.accent)
                    .overlay {
                        Rectangle()
                            .fill(RatioBar.sheen)
                    }
                    .frame(width: proxy.size.width * budgetRatio)

                Rectangle()
                    .fill(Palette.rose)
            }
            .clipShape(Capsule())
            .shadow(color: Palette.rose.opacity(.muted), radius: 3, y: 1)
        }
        .frame(height: RatioBar.standardHeight)
    }
}

private extension BudgetUsageBar {
    var budgetRatio: Double {
        max(Double(usage.budget), 0) / Double(usage.spent)
    }
}
