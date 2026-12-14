import CloudKit
import Core
import DesignSystem
import FeatureModels
import Features
import Foundation
import Notifications
import Observation
import OSLog
import Store
import SwiftUI
import Sync
import WidgetKit

extension AppModel {
    func rescheduleNotifications() async {
        guard let database = state.launch.database else {
            return
        }

        await scheduleNotifications(in: database)
    }

    func observeTheme() async {
        guard let database = state.launch.database else {
            return
        }

        await withDiscardingTaskGroup { group in
            group.addTask {
                await self.observeLook(in: database)
            }

            group.addTask {
                await self.observeStyle(in: database)
            }
        }
    }

    func observeWidgets() async {
        guard let database = state.launch.database else {
            return
        }

        await withDiscardingTaskGroup { group in
            group.addTask {
                await self.observeOverviewForWidgets(in: database)
            }

            group.addTask {
                await self.observeTemplatesForWidgets(in: database)
            }

            group.addTask {
                await self.observeTemplateOrderForWidgets(in: database)
            }

            group.addTask {
                await self.observeWeekStartForWidgets(in: database)
            }
        }
    }

    func observeNotifications() async {
        guard let database = state.launch.database else {
            return
        }

        let today = input.today

        await watch(database.notificationInputUpdates(from: today)) { input in
            await self.schedule(input)
        }
    }

    func scheduleNotifications(in database: AppDatabase) async {
        let input = try? await database.latestNotificationInput(from: input.today)

        guard let input else {
            return
        }

        await schedule(input)
    }

    func reloadWidgets() {
        runtime.widgetReload?.cancel()

        runtime.widgetReload = Task {
            try? await Task.sleep(for: Self.widgetReloadDelay)

            guard !Task.isCancelled else {
                return
            }

            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}

private extension AppModel {
    func observeLook(in database: AppDatabase) async {
        await watch(database.themeLookUpdates()) { look in
            self.input.look = look
            self.reloadWidgets()
        }
    }

    func observeStyle(in database: AppDatabase) async {
        await watch(database.styleUpdates()) { style in
            self.input.style = style
            self.reloadWidgets()
        }
    }

    func observeOverviewForWidgets(in database: AppDatabase) async {
        let today = input.today

        await watch(database.monthOverviewUpdates(on: today)) { _ in
            self.reloadWidgets()
        }
    }

    func observeTemplatesForWidgets(in database: AppDatabase) async {
        await watch(database.templateUpdates()) { _ in
            self.reloadWidgets()
        }
    }

    func observeTemplateOrderForWidgets(in database: AppDatabase) async {
        await watch(database.settingUpdates(.templateOrder)) { _ in
            self.reloadWidgets()
        }
    }

    func observeWeekStartForWidgets(in database: AppDatabase) async {
        await watch(database.settingUpdates(.weekStart)) { _ in
            self.reloadWidgets()
        }
    }

    func schedule(_ input: NotificationInput) async {
        let plan = input.plan(today: self.input.today)
        await dependencies.scheduler.apply(plan, now: dependencies.clock.now, timeZone: .current)
    }
}
