import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class ReminderModel {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: Dependencies

    public init(
        parts: ScreenParts,
        today: LocalDate,
        time: ReminderTime?,
        authorization: NotificationAuthorization = .allowed,
        permission: NotificationPermission
    ) {
        let isCustom = time.map { !Self.presets.contains($0) } ?? false

        let state = State(
            presented: Presented(
                picker: Shown(isCustom ? .timePicker : nil),
                previewDay: today.weekday
            ),
            wait: parts.wait
        )

        let input = Input(today: today, time: time, authorization: authorization)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = Dependencies(database: parts.database, permission: permission)
    }
}

extension ReminderModel {
    struct Dependencies {
        let database: AppDatabase
        let permission: NotificationPermission
    }
}

public extension ReminderModel {
    static let presets: [ReminderTime] = [19, 20, 21, 22, 23]
        .compactMap { ReminderTime(hour: $0, minute: 0) }

    static func rowText(
        time: ReminderTime?,
        authorization: NotificationAuthorization
    ) -> String {
        guard let time else {
            return "オフ"
        }

        return authorization == .denied ? "許可が必要" : time.description
    }

    func showPreview(on day: Weekday) {
        state.presented.previewDay = day
    }

    func load() async {
        let loaded: (ReminderTime?, NotificationInput)?

        do {
            let time = try await dependencies.database.setting(.reminderTime)
            let notifications = try await dependencies.database.notificationInput(from: input.today)
            loaded = (time, notifications)
        } catch {
            loaded = nil
        }

        let authorization = await dependencies.permission.authorization()

        if let (time, notifications) = loaded {
            input.time = time
            input.notifications = .loaded(notifications)
            input.lastTime = time ?? input.lastTime
        } else {
            state.notices.error.show(Self.loadFailedMessage)
            input.notifications = .failed
        }

        input.authorization = authorization
    }

    func setOn(_ isOn: Bool) async {
        await choose(isOn ? input.lastTime : nil)
    }

    func choose(_ time: ReminderTime?) async {
        input.time = time
        input.lastTime = time ?? input.lastTime
        state.notices.error.clear()

        do {
            try await dependencies.database.setSetting(.reminderTime, to: time)
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
        }

        guard time != nil else {
            return
        }

        await dependencies.permission.requestIfUndecided()
        input.authorization = await dependencies.permission.authorization()
    }

    func refreshAuthorization() async {
        input.authorization = await dependencies.permission.authorization()
    }
}

extension ReminderModel {
    static let noticeCount = 3
}

private extension ReminderModel {
    static let loadFailedMessage = "通知の設定を読めませんでした"
    static let saveFailedMessage = "通知の設定を保存できませんでした"
}

extension ReminderModel: SettingsFoldModel {
    public func foldStore() -> SettingsFoldStore {
        SettingsFoldStore(dependencies.database)
    }
}
