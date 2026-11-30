import Core
import Foundation
import Observation
import Store

public extension OnboardingModel {
    enum Page: Int, CaseIterable, Sendable {
        case welcome
        case monthStart
        case budget
        case setup
    }

    enum Route: CaseIterable, Sendable {
        case quick
        case minimal
        case full
    }

    struct Fields: ScreenEditable {
        public var path: [SetupItem] = []

        public internal(set) var route: Route?
    }

    struct Presented: ScreenEditable {
        public internal(set) var page: Page = .welcome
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
        public let monthStart: MonthStartDayModel
        public let budget: BudgetListModel
        public let setup: SetupModel
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var fields = Fields()

        public internal(set) var presented = Presented()
        public internal(set) var outcome = ScreenOutcome<Void>()

        public let notices: Notices
        public let submodels: Submodels

        init(
            monthStart: MonthStartDayModel,
            budget: BudgetListModel,
            setup: SetupModel,
            wait: ScreenWait
        ) {
            self.notices = Notices(wait: wait)

            self.submodels = Submodels(
                monthStart: monthStart,
                budget: budget,
                setup: setup
            )
        }
    }
}

extension OnboardingModel.State {
    func open(_ item: SetupItem) {
        fields.path.append(item)
    }
}

extension OnboardingModel.Route {
    var pages: [OnboardingModel.Page] {
        switch self {
        case .quick: [.welcome]
        case .minimal: [.welcome, .monthStart, .budget]
        case .full: OnboardingModel.Page.allCases
        }
    }
}
