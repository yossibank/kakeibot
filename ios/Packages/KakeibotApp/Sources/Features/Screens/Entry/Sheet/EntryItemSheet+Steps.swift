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
        guard height < Self.minPadHeight else {
            layout.keyboardHeight = height
            return
        }

        if old >= Self.minPadHeight {
            items.noteKeyboardClosed()
        }
    }

    func settleClosedKeyboard() {
        let isSubmitted = items.takeNameSubmission()
        let isClosed = items.state.presented.closedRound > 0 && layout.overlap < Self.minPadHeight

        guard isClosed, isInputting, items.output.isNaming else {
            return
        }

        if items.output.canShowAmount {
            showAmount()
        } else if isSubmitted {
            recallKeyboard()
        } else {
            leaveInput()
        }
    }

    func recallKeyboard() {
        focus = nil
        items.callKeyboard()
    }

    func refocus() {
        guard items.output.isNaming else {
            showName()
            return
        }

        focus = .name
    }
}
