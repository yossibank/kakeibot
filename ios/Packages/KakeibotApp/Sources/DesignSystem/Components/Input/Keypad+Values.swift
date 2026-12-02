import Core
import SwiftUI

extension Keypad {
    var equalsFill: Color {
        if showsDone {
            return Color.clear
        }

        return showsTax ? Palette.goldFace : Palette.lit.opacity(.subtle)
    }

    func background(
        for key: AmountCalculator.Key,
        isActive: Bool
    ) -> Color {
        switch key {
        case .digit, .doubleZero, .tripleZero, .delete, .clear: Color.clear
        case .tax: isActive ? Palette.lit.opacity(.subtle) : Color.clear
        case .operation: Palette.lit.opacity(.subtle)
        case .equals: equalsFill
        }
    }

    func stroke(
        for key: AmountCalculator.Key,
        isActive: Bool
    ) -> Color {
        switch key {
        case .delete, .clear: Palette.accent.opacity(.muted)
        case .tax: isActive ? Palette.accent : Palette.accent.opacity(.muted)
        case .equals: showsDone ? Palette.accent.opacity(.muted) : Color.clear
        default: Color.clear
        }
    }
}
