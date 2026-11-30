import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class MonthStartDayModel: SettingSaving {
    public let state: ErrorNoticeState
    public let input: Input
    public let output: Output

    let dependencies: Dependencies

    public init(
        parts: ScreenParts,
        today: LocalDate
    ) {
        let input = Input(today: today)

        self.state = ErrorNoticeState(wait: parts.wait)
        self.input = input
        self.output = Output(input: input)
        self.dependencies = Dependencies(database: parts.database)
    }
}

extension MonthStartDayModel {
    struct Dependencies {
        let database: AppDatabase
    }
}

public extension MonthStartDayModel {
    func load() async {
        do {
            input.startDay = try await dependencies.database.setting(.monthStartDay)
        } catch {
            state.notices.error.show(SettingMessage.loadFailed)
        }
    }

    func choose(_ day: MonthStartDay) async {
        let chosen = day.shifted(by: input.startDay.shift)
        await save(chosen)
    }

    func choose(_ shift: HolidayShift) async {
        let chosen = input.startDay.shifted(by: shift)
        await save(chosen)
    }
}

private extension MonthStartDayModel {
    func save(_ startDay: MonthStartDay) async {
        let previous = input.startDay

        input.startDay = startDay

        await saveSetting(startDay, for: .monthStartDay, in: dependencies.database) {
            input.startDay = previous
        }
    }
}

extension MonthStartDayModel: SettingsFoldModel {
    public func foldStore() -> SettingsFoldStore {
        SettingsFoldStore(dependencies.database)
    }
}
