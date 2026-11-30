import Core
import Foundation
import Observation
import Store

public extension AssetsModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var list: Loadable<EntryList> = .loading
        public internal(set) var rewardBank: RewardBank?

        var summary: AssetsSummary

        init(summary: AssetsSummary) {
            self.summary = summary
        }
    }
}
