import Core
import Observation
import Store

public extension ReviewModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var today: LocalDate
        public internal(set) var scale: ReviewPeriod.Scale = .month
        public internal(set) var kind: ReviewKind = .expense
        public internal(set) var monthStartDay: MonthStartDay = .first
        public internal(set) var weekStart: Weekday = .sunday
        public internal(set) var budgets: [Budget] = []
        public internal(set) var carryoverFrom: YearMonth?
        public internal(set) var stampBook: StampBook?
        public internal(set) var list: Loadable<EntryList> = .loading
        public internal(set) var isStoreReviewClosed = true
        public internal(set) var historyCount = 0

        var noSpendDays: Set<LocalDate> = []
        var recurrings: [Recurring] = []

        init(today: LocalDate) {
            self.today = today
        }
    }
}
