import AppWidget
import SwiftUI
import WidgetKit

@main
struct KakeibotWidgetBundle: WidgetBundle {
    var body: some Widget {
        BudgetWidget()

        BudgetLockWidget()

        QuickRecordWidget()

        CalendarWidget()

        EntryControl()
    }

    init() {
        WidgetFonts.register()
    }
}
