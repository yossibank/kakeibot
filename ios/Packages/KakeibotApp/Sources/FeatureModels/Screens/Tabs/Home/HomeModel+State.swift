import Core
import Foundation
import Observation
import Store

public extension HomeModel {
    struct PendingDay: Equatable, Sendable {
        public private(set) var date: LocalDate?

        public init() {}
    }

    enum ShelfPage: Hashable, Sendable {
        case editing
    }

    struct Fields: ScreenEditable {
        public var templateType: Entry.Kind = .expense
        public var billPage = 0
        public var shelfQuery = ""
    }

    struct Presented: ScreenEditable {
        public var stamp = Shown<StampBook.Tally>()
        public var shelf = Shown<ShelfPage>()
        public var row = Shown<Entry.ID>()
        public var glow = Shown<SetupItem>()

        public internal(set) var customized: SetupItem?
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
        public var fields = Fields()
        public var presented = Presented()

        public let notices: Notices

        public internal(set) var outcome = ScreenOutcome<EntryChange>()
        public internal(set) var pendingDay = PendingDay()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }

    struct TemplateSection: Identifiable {
        public let id: EntryCategory.ID
        public let title: String
        public let templates: [EntryTemplate]
    }
}

public extension HomeModel.PendingDay {
    mutating func pick(_ date: LocalDate) {
        self.date = date
    }

    mutating func take() -> LocalDate? {
        let date = date
        self.date = nil
        return date
    }
}

extension HomeModel.State {
    func pickStampDay(_ date: LocalDate) {
        pendingDay.pick(date)
        presented.stamp.closeAll()
    }

    func takePendingDay() -> LocalDate? {
        guard pendingDay.date != nil else {
            return nil
        }

        return pendingDay.take()
    }

    func closeShelf() {
        if !fields.shelfQuery.isEmpty {
            fields.shelfQuery = ""
        }

        if presented.shelf.current != nil {
            presented.shelf.closeAll()
        }
    }

    func customize(_ item: SetupItem) {
        presented.customized = item
    }

    func finishCustomizing() {
        guard let customized = presented.customized else {
            return
        }

        presented.customized = nil
        presented.glow.show(customized)
    }
}
