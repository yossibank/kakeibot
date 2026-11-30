import Core
import Foundation
import Observation
import Store

public extension TemplateEditModel {
    enum Panel: Hashable, Sendable {
        case amount
        case tag
        case memo
    }

    struct Fields: ScreenEditable {
        public var name = ""
        public var memo = ""
        public var billShift = 0

        public internal(set) var walletId: Wallet.ID?
        public internal(set) var categoryId: EntryCategory.ID?
        public internal(set) var tagId: EntryTag.ID?
    }

    struct Presented: ScreenEditable {
        public var panel = Shown<Panel>()
        public var tagCategory = Shown<EntryCategory>()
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
