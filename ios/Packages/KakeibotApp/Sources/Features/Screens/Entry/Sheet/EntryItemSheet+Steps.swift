import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    func followStep() {
        if isInputting, items.output.isNaming {
            focus = .name
        } else if focus == .name {
            focus = nil
        }
    }

    func followKeyboard(from old: CGFloat, to height: CGFloat) {
        let isClosedWhileNaming = old >= Self.minPadHeight && items.output.isNaming

        if height >= Self.minPadHeight {
            layout.keyboardHeight = height
        } else if isClosedWhileNaming {
            leaveInput()
        }
    }

    func refocus() {
        guard items.output.isNaming else {
            showName()
            return
        }

        guard focus != .name else {
            return
        }

        items.callKeyboard()
    }
}
