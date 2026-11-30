import Core
import Foundation
import Observation
import Store

public extension ReminderModel {
    @MainActor
    final class Output {
        let input: Input
        let state: State

        init(
            input: Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension ReminderModel.Output {
    var isSettled: Bool {
        input.notifications.isSettled
    }

    var isOn: Bool {
        input.time != nil
    }

    var isDenied: Bool {
        isOn && input.authorization == .denied
    }

    var upcomingNotices: [PlannedNotification] {
        guard let notifications = input.notifications.value else {
            return []
        }

        let plan = NotificationPlan.notifications(
            today: input.today,
            reminderTime: input.time,
            recordedDates: notifications.recordedDates,
            recurrings: notifications.recurrings,
            names: notifications.names,
            shortages: notifications.shortages
        )

        let notices = plan.filter { notification in
            if case .recurring = notification.route {
                true
            } else {
                false
            }
        }

        return Array(notices.prefix(ReminderModel.noticeCount))
    }

    var isCustom: Bool {
        input.time.map { !ReminderModel.presets.contains($0) } ?? false
    }

    var previewMessage: ReminderMessage {
        ReminderMessage(on: state.presented.previewDay)
    }
}
