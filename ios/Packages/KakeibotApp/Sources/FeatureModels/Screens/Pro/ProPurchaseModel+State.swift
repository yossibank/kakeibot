import Foundation
import Observation
import OSLog

public extension ProPurchaseModel {
    enum Work: Hashable, Sendable {
        case purchase
        case restore
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public let notices: Notices

        public internal(set) var outcome = ScreenOutcome<Work>()

        public let task = ModelTask<Work>()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

public extension ProPurchaseModel.Work {
    var title: String {
        switch self {
        case .purchase: "確かめています"
        case .restore: "購入を確かめています"
        }
    }
}
