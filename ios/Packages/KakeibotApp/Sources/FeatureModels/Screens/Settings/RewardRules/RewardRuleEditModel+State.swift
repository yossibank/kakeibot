import Core
import Foundation
import Observation
import Store

public extension RewardRuleEditModel {
    enum Panel: Hashable, Sendable {
        case amount
    }

    struct Fields: ScreenEditable {
        public var name = ""
    }

    struct Presented: ScreenEditable {
        public var panel = Shown<Panel>()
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
        public internal(set) var calculator = AmountCalculator()

        public let icon = SettingsIconEditorModel(glyph: .giftbox)
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var fields = Fields()
        public var presented = Presented()

        public internal(set) var submodels = Submodels()

        public let notices: Notices

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

extension RewardRuleEditModel.State {
    func press(_ key: AmountCalculator.Key) {
        submodels.calculator.press(key)
    }

    func apply(
        _ rule: RewardRule,
        icon saved: Icon
    ) {
        fields.name = rule.name
        submodels.calculator = AmountCalculator(amount: rule.amount)
        submodels.icon.apply(saved)
    }
}
