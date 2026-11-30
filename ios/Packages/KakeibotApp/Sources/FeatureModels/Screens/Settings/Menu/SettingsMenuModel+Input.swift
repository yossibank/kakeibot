import Core
import Foundation
import Observation
import Store

public extension SettingsMenuModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var monthStartDay: MonthStartDay = .first
        public internal(set) var launchScreen: LaunchScreen = .home
        public internal(set) var reminderTime: ReminderTime?
        public internal(set) var theme: ThemeChoice = .system
        public internal(set) var customThemes: [Theme] = []
        public internal(set) var syncStatus = SyncStatus.off
        public internal(set) var backupExportedAt: Date?
        public internal(set) var firstEntryCreatedAt: Date?
        public internal(set) var usesFun: Bool?
        public internal(set) var authorization: NotificationAuthorization = .allowed
    }
}
