import Core
import Foundation
import Observation
import Store

public extension RecurringListModel {
    @MainActor
    @Observable
    final class Input: SettingsBoardInput {
        public internal(set) var snapshot: [Recurring]?
        public internal(set) var list: EntryList?
        public internal(set) var monthStartDay: MonthStartDay = .first

        public let hint = SettingsFoldInput.hint(.recurrings)
        public let hiddenList = SettingsFoldInput.hiddenList(.recurrings)
        public let today: LocalDate

        init(today: LocalDate) {
            self.today = today
        }
    }
}
