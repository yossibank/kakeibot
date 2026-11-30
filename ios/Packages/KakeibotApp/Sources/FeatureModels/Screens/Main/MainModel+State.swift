import Core
import Observation

public extension MainModel {
    struct EntryLaunch: Equatable, Sendable {
        public private(set) var startsReceipt = false
        public private(set) var isWarming = true

        public init() {}
    }

    struct TabSelection: Equatable, Sendable {
        public private(set) var current: Tab = .home
        public private(set) var visited: Set<Tab> = [.home]

        public init() {}
    }

    enum Tab: Hashable, Sendable {
        case home
        case records
        case review
        case assets
    }

    enum Sheet: Hashable, Identifiable, Sendable {
        case new
        case edit(Entry.ID)
        case settings
        case template(EntryTemplate)
        case newTemplate
        case templates
        case transfer
        case wallet(Wallet.ID)
        case recurring(Recurring.ID)
        case periodRecurrings
        case setup(SetupItem)
        case reward
        case whatsNew(seenVersion: String?)
    }

    struct Presented: ScreenEditable {
        public var sheet = Shown<Sheet>()
    }

    @MainActor
    struct Notices {
        public let undo: DeletionUndo

        public private(set) var round = 0
    }

    @MainActor
    struct Submodels {
        public internal(set) var draft: EntryModel
    }

    @MainActor
    @Observable
    final class State {
        public var presented = Presented()

        public internal(set) var notices: Notices
        public internal(set) var submodels: Submodels
        public internal(set) var tabs = TabSelection()
        public internal(set) var entry = EntryLaunch()

        public let round = ObservationRound()

        @ObservationIgnored private var foreground = ForegroundReturn()

        init(
            draft: EntryModel,
            undo: DeletionUndo
        ) {
            self.notices = Notices(undo: undo)
            self.submodels = Submodels(draft: draft)
        }
    }
}

public extension MainModel.EntryLaunch {
    mutating func startReceipt() {
        startsReceipt = true
    }

    mutating func clearReceipt() {
        startsReceipt = false
    }

    mutating func finishWarming() {
        isWarming = false
    }
}

public extension MainModel.TabSelection {
    mutating func select(_ tab: MainModel.Tab) {
        current = tab
        visited.insert(tab)
    }
}

extension MainModel.State {
    func select(_ tab: MainModel.Tab) {
        tabs.select(tab)
    }

    func changeScene(to phase: ForegroundReturn.Phase) {
        if foreground.receive(phase) {
            round.restart()
        }
    }

    func hideTabNotices() {
        notices.nextRound()
    }

    func finishWarmingEntry() {
        guard entry.isWarming else {
            return
        }

        entry.finishWarming()
    }

    func startReceipt() {
        entry.startReceipt()
    }

    func replaceDraft(with draft: EntryModel) {
        entry.clearReceipt()
        submodels.draft = draft
    }
}

public extension MainModel.Sheet {
    var id: Self {
        self
    }
}

extension MainModel.Notices {
    mutating func nextRound() {
        round += 1
    }
}
