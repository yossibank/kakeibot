import Core
import Observation
import Store

public extension HomeSectionListModel {
    struct Dragging: Equatable, Sendable {
        public let section: HomeSection
        public let start: Int
    }

    struct Fields: ScreenEditable {
        public internal(set) var layout = HomeLayout.standard
    }

    struct Presented: Equatable, Sendable {
        public internal(set) var dragging: Dragging?
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    struct Submodels {
        public let home: HomeModel
        public let setup: SetupModel
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var fields = Fields()

        public let notices: Notices
        public let submodels: Submodels

        public internal(set) var presented = Presented()

        init(
            home: HomeModel,
            setup: SetupModel,
            wait: ScreenWait
        ) {
            self.notices = Notices(wait: wait)
            self.submodels = Submodels(home: home, setup: setup)
        }
    }
}

public extension HomeSectionListModel.State {
    var homeErrorNotice: ErrorNotice {
        submodels.home.state.errorNotice
    }
}
