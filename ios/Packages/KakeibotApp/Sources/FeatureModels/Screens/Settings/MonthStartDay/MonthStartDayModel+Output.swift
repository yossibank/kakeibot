import Core
import Foundation
import Observation
import Store

public extension MonthStartDayModel {
    @MainActor
    final class Output {
        let input: Input

        init(input: Input) {
            self.input = input
        }
    }
}

public extension MonthStartDayModel.Output {
    var month: YearMonth {
        input.today.periodMonth(startingOn: input.startDay)
    }

    var periodText: String {
        let period = month.period(startingOn: input.startDay)
        return PeriodText.range(period)
    }

    var shiftNote: String {
        let startDay = input.startDay
        let start = month.period(startingOn: startDay).lowerBound
        let unshiftedDay = startDay.shifted(by: .none)
        let unshifted = month.period(startingOn: unshiftedDay).lowerBound

        if startDay.shift == .none {
            return "土日・祝日でも、そのまま数えます"
        }

        if start == unshifted {
            return "今の期間の始まりは、平日です"
        }

        return "\(PeriodText.weekdayDate(unshifted))を \(PeriodText.weekdayDate(start))にずらしています"
    }
}
