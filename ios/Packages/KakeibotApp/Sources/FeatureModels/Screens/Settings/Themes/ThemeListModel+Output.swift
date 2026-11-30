import Core
import Observation
import Store

public extension ThemeListModel {
    @MainActor
    final class Output {
        let input: Input

        init(input: Input) {
            self.input = input
        }
    }
}

public extension ThemeListModel.Output {
    var currentPalette: ThemePalette {
        palette(of: input.current)
    }

    func theme(of choice: ThemeChoice) -> Theme? {
        guard case let .custom(id) = choice else {
            return nil
        }

        return input.customThemes.first { $0.id == id }
    }

    func palette(of choice: ThemeChoice) -> ThemePalette {
        switch choice {
        case .system: ThemePreset.white.palette
        case let .preset(preset): preset.palette
        case .custom: theme(of: choice)?.palette ?? ThemePreset.white.palette
        }
    }
}
