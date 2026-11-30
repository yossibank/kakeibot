import Core
import Foundation
import Observation
import Store

public extension BudgetListModel {
    enum Target: Hashable, Identifiable, Sendable {
        case total
        case category(EntryCategory)
    }

    struct Cleared: Hashable {
        public let target: Target
        public let amount: Int
        public let month: YearMonth
    }

    struct Suggestion: Hashable {
        public let title: String
        public let amount: Int
    }

    enum Prompt: Hashable, Sendable {
        case discard
    }

    struct Presented: ScreenEditable {
        public var prompt = Shown<Prompt>()

        public internal(set) var editing: Target?
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice
        public let cleared: UndoNotice<Cleared>
        public let resetFrom: UndoNotice<YearMonth>

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
            self.cleared = UndoNotice(wait: wait)
            self.resetFrom = UndoNotice(wait: wait)
        }
    }

    struct Submodels {
        public internal(set) var calculator = AmountCalculator()
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var presented = Presented()

        public internal(set) var submodels = Submodels()

        public let notices: Notices

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

extension BudgetListModel.State {
    func choose(_ suggestion: BudgetListModel.Suggestion) {
        submodels.calculator = AmountCalculator(amount: suggestion.amount)
    }

    func press(_ key: AmountCalculator.Key) {
        submodels.calculator.press(key)
    }
}

public extension BudgetListModel.Target {
    var id: EntryCategory.ID? {
        categoryId
    }

    var categoryId: EntryCategory.ID? {
        switch self {
        case .total: nil
        case let .category(category): category.id
        }
    }

    var title: String {
        switch self {
        case let .category(category): "\(category.name)の予算"
        case .total: "月全体の予算"
        }
    }
}
