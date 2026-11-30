import Core
import Foundation
import Observation
import Store

public extension ReminderModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var time: ReminderTime?
        public internal(set) var authorization: NotificationAuthorization

        public let hint = SettingsFoldInput.hint(.reminder)

        var lastTime: ReminderTime
        var notifications: Loadable<NotificationInput> = .loading

        let today: LocalDate

        init(
            today: LocalDate,
            time: ReminderTime?,
            authorization: NotificationAuthorization
        ) {
            self.today = today
            self.time = time
            self.lastTime = time ?? .evening
            self.authorization = authorization
        }
    }
}
