import Core
import Foundation
import Observation
import Store

public extension BackupModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var isSyncActive = false
        public internal(set) var previous: [Previous] = []

        public let hint = SettingsFoldInput.hint(.backup)
    }
}
