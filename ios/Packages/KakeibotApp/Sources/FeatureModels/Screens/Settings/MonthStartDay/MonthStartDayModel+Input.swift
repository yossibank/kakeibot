import Core
import Foundation
import Observation
import Store

public extension MonthStartDayModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var startDay: MonthStartDay = .first

        public let hint = SettingsFoldInput.hint(.monthStartDay)

        let today: LocalDate

        init(today: LocalDate) {
            self.today = today
        }
    }
}
