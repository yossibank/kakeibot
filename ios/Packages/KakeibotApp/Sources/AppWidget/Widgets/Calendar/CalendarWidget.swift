import SwiftUI
import WidgetKit

public struct CalendarWidget: Widget {
    public var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: "CalendarWidget",
            provider: CalendarWidgetProvider()
        ) { entry in
            CalendarWidgetView(entry: entry)
        }
        .configurationDisplayName("カレンダー")
        .description("多く使った日ほど濃い色で出します。中と大は Pro で使えます")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }

    public init() {}
}
