import Core
import Foundation
import Observation
import Store

public extension AssetsAdjustmentModel {
    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    @MainActor
    struct Submodels {
        public internal(set) var calculator = AmountCalculator()
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public let notices: Notices

        public internal(set) var submodels = Submodels()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

extension AssetsAdjustmentModel.State {
    func press(_ key: AmountCalculator.Key) {
        submodels.calculator.press(key)
    }
}
