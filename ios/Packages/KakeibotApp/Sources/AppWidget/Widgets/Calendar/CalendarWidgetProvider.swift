import Core
import Foundation
import Store
import WidgetKit

struct CalendarWidgetProvider: WidgetTimelineProvider {
    typealias Entry = CalendarWidgetEntry
}

extension CalendarWidgetProvider {
    static func timeline(
        at now: Date,
        isPreview: Bool
    ) async -> Timeline<CalendarWidgetEntry> {
        let today = LocalDate(now, in: .current)

        guard
            let database = try? AppDatabase.appGroupForReading(),
            let overview = try? await database.widgetOverview(on: today)
        else {
            return fallbackTimeline(at: now, isPreview: isPreview)
        }

        let look = await database.widgetLook()
        let weekStart = await (try? database.setting(.weekStart)) ?? .sunday
        let style = await database.widgetStyle()
        let isUnlocked = await WidgetPro.isUnlocked()
        let summary = CalendarWidgetSummary(overview, weekStart: weekStart)

        let current = CalendarWidgetEntry(
            date: now,
            summary: summary,
            isUnlocked: isUnlocked,
            look: look,
            style: style
        )

        guard let midnight = WidgetTimeline.nextMidnight(after: now) else {
            return Timeline(entries: [current], policy: .never)
        }

        let nextDay = today.adding(days: 1)
        let tomorrow = overview.moved(to: nextDay)
        let nextSummary = CalendarWidgetSummary(tomorrow, weekStart: weekStart)

        let next = CalendarWidgetEntry(
            date: midnight,
            summary: nextSummary,
            isUnlocked: isUnlocked,
            look: look,
            style: style
        )

        return Timeline(entries: [current, next], policy: .atEnd)
    }
}
