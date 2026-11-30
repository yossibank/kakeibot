import Core
import Foundation
import Observation
import Store

public extension SettingsMenuResetModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var count = 0
        public internal(set) var hasSharedWallets = false
    }
}
