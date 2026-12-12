import Core
import Foundation
import WidgetKit

struct CalendarWidgetEntry: WidgetFallbackEntry {
    let date: Date
    let summary: CalendarWidgetSummary?
    let isUnlocked: Bool
    let look: ThemeLook
    let style: ThemeStyle
}

extension CalendarWidgetEntry {
    static func empty(at date: Date) -> CalendarWidgetEntry {
        CalendarWidgetEntry(
            date: date,
            summary: nil,
            isUnlocked: true,
            look: .followsDevice,
            style: .standard
        )
    }

    static func sample(at date: Date) -> CalendarWidgetEntry {
        let today = LocalDate(date, in: .current)

        return CalendarWidgetEntry(
            date: date,
            summary: .sample(on: today),
            isUnlocked: true,
            look: .followsDevice,
            style: .standard
        )
    }
}
