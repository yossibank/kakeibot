import Core
import Observation
import Store

@MainActor
@Observable
public final class SettingsMenuValueModel<Value: Equatable & Sendable>: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: Dependencies

    public init(
        parts: ScreenParts,
        key: SettingKey<Value>
    ) {
        let state = State(wait: parts.wait)
        let input = Input(value: key.defaultValue)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = Dependencies(database: parts.database, key: key)
    }
}

extension SettingsMenuValueModel {
    struct Dependencies {
        let database: AppDatabase
        let key: SettingKey<Value>
    }
}

public extension SettingsMenuValueModel {
    func load() async {
        let key = dependencies.key
        input.value = await (try? dependencies.database.setting(key)) ?? key.defaultValue
        state.choice.clear()
    }

    func choose(_ newValue: Value) async {
        state.choice.begin(newValue)

        do {
            try await dependencies.database.setSetting(dependencies.key, to: newValue)
            input.value = newValue
        } catch {
            state.notices.error.show(SettingMessage.saveFailed, for: error)
        }

        state.choice.end(newValue)
    }
}
