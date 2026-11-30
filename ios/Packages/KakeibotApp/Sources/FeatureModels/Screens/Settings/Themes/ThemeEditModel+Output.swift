import Core
import Foundation
import Observation
import Store

public extension ThemeEditModel {
    @MainActor
    final class Output {
        let state: State

        init(state: State) {
            self.state = state
        }
    }
}

public extension ThemeEditModel.Output {
    var palette: ThemePalette {
        state.fields.draft.palette ?? .night
    }

    func isAvailable(
        _ hex: String,
        for slot: ThemeEditModel.Slot
    ) -> Bool {
        if slot == .surface {
            let background = state.fields.draft.background
            return ThemeEditModel.isLight(hex) == ThemeEditModel.isLight(background)
        }

        var draft = state.fields.draft

        draft[keyPath: slot.keyPath] = hex

        return ThemeEditModel.isReadable(draft, slot)
    }
}
