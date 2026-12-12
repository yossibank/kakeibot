import Core
import Observation
import Store

@MainActor
@Observable
public final class ThemeListModel {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: Dependencies

    public init(
        parts: ScreenParts,
        appIcon: AppIconListModel
    ) {
        let input = Input()

        self.state = State(wait: parts.wait)
        self.input = input
        self.output = Output(input: input)

        self.dependencies = Dependencies(
            database: parts.database,
            clock: parts.clock,
            appIcon: appIcon
        )
    }
}

extension ThemeListModel {
    struct Dependencies {
        let database: AppDatabase
        let clock: ScreenClock
        let appIcon: AppIconListModel
    }
}

public extension ThemeListModel {
    func choose(
        _ choice: ThemeChoice,
        isPro: Bool
    ) async {
        if case .custom = choice,
           choice != input.current,
           !isPro {
            present(.offer(.select(choice)))
            return
        }

        await select(choice)
    }

    func create(
        base: ThemePalette?,
        isPro: Bool
    ) {
        present(isPro ? .editing(.new(base: base)) : .offer(.create(base: base)))
    }

    func unlock() async {
        guard let offer = state.presented.overlay.current?.offer else {
            return
        }

        switch offer {
        case let .create(base):
            present(.editing(.new(base: base)))

        case let .select(choice):
            close(.offer(offer))
            await select(choice)
        }
    }

    func load() async {
        do {
            input.current = try await dependencies.database.setting(.theme)
            input.customThemes = try await dependencies.database.customThemes()
        } catch {
            state.notices.error.show(SettingMessage.loadFailed)
        }
    }

    func select(_ choice: ThemeChoice) async {
        guard choice != input.current else {
            return
        }

        let previous = input.current

        input.current = choice

        do {
            try await dependencies.database.setSetting(.theme, to: choice)
        } catch {
            input.current = previous
            state.notices.error.show(SettingMessage.saveFailed, for: error)
            return
        }

        guard let icon = AppIconChoice(choice) else {
            state.presented.suggestedIcon = nil
            return
        }

        state.presented.suggestedIcon = icon == dependencies.appIcon.input.current ? nil : icon
    }

    func use(_ icon: AppIconChoice?) async {
        state.presented.suggestedIcon = nil

        guard let icon else {
            return
        }

        await dependencies.appIcon.select(icon)
    }

    func dismissSuggestion() {
        state.presented.suggestedIcon = nil
    }

    func receive(_ deletion: Deletion) {
        state.notices.deletion.show(deletion)
    }

    func restore(_ deletion: Deletion) async {
        do {
            try await dependencies.database.restore(deletion, at: dependencies.clock.now)
        } catch {
            state.notices.error.show(Self.restoreFailedMessage, for: error)
        }

        await load()
    }

    func press(_ choice: ThemeChoice?) {
        if state.presented.pressing != choice {
            state.presented.pressing = choice
        }
    }

    func present(_ overlay: ThemeListModel.Overlay) {
        if state.presented.overlay.current != overlay {
            state.presented.overlay.show(overlay)
        }
    }

    func close(_ overlay: ThemeListModel.Overlay?) {
        if let overlay,
           state.presented.overlay.current == overlay {
            state.presented.overlay.closeAll()
        }
    }
}

private extension ThemeListModel {
    static let restoreFailedMessage = "元に戻せませんでした"
}

extension ThemeListModel: SettingsFoldModel {
    public func foldStore() -> SettingsFoldStore {
        SettingsFoldStore(dependencies.database)
    }
}
