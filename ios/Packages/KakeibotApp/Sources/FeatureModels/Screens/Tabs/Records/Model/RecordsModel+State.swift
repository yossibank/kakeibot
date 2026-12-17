import Core
import Observation
import Store

public extension RecordsModel {
    struct MonthCursor: Equatable, Sendable {
        public private(set) var month: YearMonth
        public private(set) var isMovingForward = true

        public init(month: YearMonth) {
            self.month = month
        }
    }

    enum BatchTarget: Hashable, Identifiable, Sendable {
        case category(Entry.Kind)
        case wallet
    }

    enum FilterTab: Hashable, Sendable {
        case expense
        case income
        case wallet
        case tag
    }

    enum Prompt: Hashable, Sendable {
        case delete
    }

    enum Adding: Hashable, Sendable {
        case mark
    }

    enum Panel: Equatable, Identifiable, Sendable {
        case markMenu(LocalDate)
        case stamp(LocalDate)
        case reward(LocalDate)
        case batch(BatchTarget)
        case filter
        case adjustment(AdjustmentRow)
    }

    struct Fields: ScreenEditable {
        public var selectedDate: LocalDate?
        public var searchText = ""
        public var filter = EntryFilter()
        public var filterTab: FilterTab = .expense

        public internal(set) var isSearching = false
        public internal(set) var selection: Set<Entry.ID>?
    }

    struct Presented: ScreenEditable {
        public var panel = Shown<Panel>()
        public var prompt = Shown<Prompt>()
        public var adding = Shown<Adding>()

        public internal(set) var openItemIds: Set<Entry.ID> = []
        public internal(set) var freshIds: Set<Entry.ID> = []
        public internal(set) var isUpcomingOpen = false
        public internal(set) var pendingDeleteIDs: [Entry.ID] = []
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice
        public let clearedSearches: UndoNotice<[String]>

        init(wait: ScreenWait) {
            let undoWait = wait.lasting(RecordsModel.clearedSearchesDuration)

            self.error = ErrorNotice(wait: wait)
            self.clearedSearches = UndoNotice(wait: undoWait)
        }
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var fields = Fields()
        public var presented = Presented()

        public let notices: Notices

        public internal(set) var outcome = ScreenOutcome<Deletion>()
        public internal(set) var cursor: MonthCursor

        init(
            month: YearMonth,
            wait: ScreenWait
        ) {
            self.notices = Notices(wait: wait)
            self.cursor = MonthCursor(month: month)
        }
    }
}

public extension RecordsModel.MonthCursor {
    mutating func move(by months: Int) {
        month = month.adding(months: months)
    }

    mutating func show(_ month: YearMonth) {
        self.month = month
    }

    mutating func head(forward isForward: Bool) {
        isMovingForward = isForward
    }
}

public extension RecordsModel.Panel {
    enum Key: Hashable, Sendable {
        case markMenu(LocalDate)
        case stamp(LocalDate)
        case reward(LocalDate)
        case batch(RecordsModel.BatchTarget)
        case filter
        case adjustment(Adjustment.ID)
    }
}

public extension RecordsModel.Panel {
    var id: Key {
        switch self {
        case let .markMenu(date): .markMenu(date)
        case let .stamp(date): .stamp(date)
        case let .reward(date): .reward(date)
        case let .batch(target): .batch(target)
        case .filter: .filter
        case let .adjustment(row): .adjustment(row.id)
        }
    }

    var isSheet: Bool {
        switch self {
        case .markMenu: false
        case .stamp, .reward, .batch, .filter, .adjustment: true
        }
    }
}

public extension RecordsModel.BatchTarget {
    var id: Self {
        self
    }
}

public extension RecordsModel.State {
    var markMenuDate: LocalDate? {
        guard case let .markMenu(date) = presented.panel.current else {
            return nil
        }

        return date
    }

    var sheet: RecordsModel.Panel? {
        presented.panel.sheet
    }
}

public extension Shown<RecordsModel.Panel> {
    var sheet: Value? {
        get {
            current?.isSheet == true ? current : nil
        }
        set {
            if let newValue {
                show(newValue)
            } else if current?.isSheet == true {
                closeAll()
            }
        }
    }
}
