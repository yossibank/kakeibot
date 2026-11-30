import Core
import Foundation
import Observation
import Store

public extension SyncModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var isOn = false
        public internal(set) var account = SyncAccount.available
        public internal(set) var stopReason: SyncStopReason?
        public internal(set) var sendProblem: SyncSendProblem?
        public internal(set) var isFetching = false
        public internal(set) var syncedAt: Date?
        public internal(set) var shares: [WalletShare] = []
        public internal(set) var joined: [JoinedShare] = []

        public let hint = SettingsFoldInput.hint(.sync)

        var members: Loadable<[SyncParticipant]> = .loading
        var pending: Loadable<Int> = .loading
    }
}
