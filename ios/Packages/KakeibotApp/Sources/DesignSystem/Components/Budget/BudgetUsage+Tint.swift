import Core
import SwiftUI

public extension BudgetUsage {
    var tint: Color {
        if isOver {
            return Palette.negative
        }

        return isNearLimit ? Palette.caution : Palette.accent
    }

    var amountTint: Color {
        isOver || isNearLimit
            ? tint
            : Palette.accentStrong
    }
}
