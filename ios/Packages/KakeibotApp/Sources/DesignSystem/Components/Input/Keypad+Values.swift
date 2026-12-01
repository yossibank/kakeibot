import Core
import SwiftUI

extension Keypad {
    func background(
        for key: AmountCalculator.Key,
        isActive: Bool
    ) -> Color {
        switch key {
        case .digit, .doubleZero, .tripleZero, .delete, .clear: Color.clear
        case .tax: isActive ? Palette.lit.opacity(.subtle) : Color.clear
        case .operation: Palette.lit.opacity(.subtle)
        case .equals: showsDone ? Color.clear : Palette.goldFace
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
