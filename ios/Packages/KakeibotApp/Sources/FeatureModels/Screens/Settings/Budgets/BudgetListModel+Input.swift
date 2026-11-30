import Core
import Foundation
import Observation
import Store

public extension BudgetListModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var month: YearMonth
        public internal(set) var monthStartDay: MonthStartDay = .first
        public internal(set) var budgets: [Budget] = []
        public internal(set) var categoryList: CategoryList?
        public internal(set) var entryList: EntryList?
        public internal(set) var recurrings: [Recurring] = []
        public internal(set) var carryoverFrom: YearMonth?

        public let hint = SettingsFoldInput.hint(.budgets)

        let today: LocalDate

        init(today: LocalDate) {
            self.today = today
            self.month = today.yearMonth
        }
    }
}
