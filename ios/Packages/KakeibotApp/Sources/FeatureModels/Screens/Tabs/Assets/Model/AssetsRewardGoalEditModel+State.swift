import Core
import Foundation
import Observation
import Store

public extension AssetsRewardGoalEditModel {
    enum Panel: Hashable, Sendable {
        case amount
    }

    struct Fields: ScreenEditable {
        public var name: String
    }

    struct Presented: ScreenEditable {
        public var panel: Shown<Panel>
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    @MainActor
    struct Submodels {
        public internal(set) var calculator: AmountCalculator
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var fields: Fields
        public var presented: Presented

        public let notices: Notices

        public internal(set) var submodels: Submodels

        init(
            name: String,
            amount: Int,
            panel: Panel?,
            wait: ScreenWait
        ) {
            self.notices = Notices(wait: wait)
            self.presented = Presented(panel: Shown(panel))
            self.fields = Fields(name: name)
            self.submodels = Submodels(calculator: AmountCalculator(amount: amount))
        }
    }
}

extension AssetsRewardGoalEditModel.State {
    func press(_ key: AmountCalculator.Key) {
        submodels.calculator.press(key)
    }
}
