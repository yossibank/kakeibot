import Core
import Observation
import Store

@MainActor
@Observable
public final class MainModel: ScreenPerforming {
    public let state: State
    public let input: Input

    let dependencies: Dependencies

    public convenience init(
        parts: ScreenParts,
        today: LocalDate
    ) {
        self.init(
            parts: parts,
            today: today,
            closeDelay: Self.sheetCloseDelay,
            warmupDuration: Self.entryWarmupDuration
        )
    }

    init(
        parts: ScreenParts,
        today: LocalDate,
        closeDelay: Duration,
        warmupDuration: Duration
    ) {
        let draft = EntryModel(parts: parts, date: today)
        let undo = DeletionUndo(parts: parts)

        self.state = State(draft: draft, undo: undo)
        self.input = Input(today: today)

        self.dependencies = Dependencies(
            parts: parts,
            closeDelay: closeDelay,
            warmupDuration: warmupDuration
        )
    }
}

extension MainModel {
    struct Dependencies {
        let parts: ScreenParts
        let closeDelay: Duration
        let warmupDuration: Duration
    }
}

public extension MainModel {
    static let sheetCloseDelay: Duration = .milliseconds(600)
    static let entryWarmupDuration: Duration = .milliseconds(500)

    func start(choosesTab: Bool) async {
        let screen = await (try? dependencies.parts.database.setting(.launchScreen)) ?? .home

        if choosesTab {
            select(Self.tab(for: screen))
        }

        input.launchScreen = screen
    }

    func warmUpEntry() async {
        try? await Task.sleep(for: dependencies.warmupDuration)
        finishWarmingEntry()
    }

    func openLaunchSheet(preferring sheet: Sheet?) {
        if let sheet {
            state.presented.sheet.show(sheet)
        } else if input.launchScreen == .entry {
            state.presented.sheet.show(.new)
        }
    }

    func open(_ route: PlannedNotification.Route) async {
        if state.presented.sheet.current != nil {
            await closeSheet()
        }

        switch route {
        case .home:
            select(.home)

        case let .entry(date):
            select(.home)
            state.submodels.draft.setDate(date)
            state.presented.sheet.show(.new)

        case let .recurring(id):
            state.presented.sheet.show(.recurring(id))

        case let .template(id):
            select(.home)
            state.presented.sheet.item = await templateSheet(id)

        case .newTemplate:
            select(.home)
            state.presented.sheet.show(.newTemplate)

        case .receipt:
            select(.home)
            state.submodels.draft.setDate(input.today)
            startReceipt()
            state.presented.sheet.show(.new)

        case .pro:
            state.presented.sheet.show(.pro)
        }
    }

    func move(
        to tab: Tab?,
        opening sheet: Sheet?
    ) async {
        await closeSheet()

        if let tab {
            select(tab)
        }

        if let sheet {
            state.presented.sheet.show(sheet)
        }
    }

    func receive(_ deletion: Deletion) {
        state.notices.undo.state.notices.deletion.show(deletion)
    }

    func addEntry(on date: LocalDate) {
        state.submodels.draft.setDate(date)
        state.presented.sheet.show(.new)
    }

    func addTransfer() {
        state.submodels.draft.select(.transfer)
        state.presented.sheet.show(.transfer)
    }

    @discardableResult
    func prepareDraft() -> Task<Void, Never> {
        let draft = EntryModel(parts: dependencies.parts, date: input.today)

        replaceDraft(with: draft)

        return draft.perform {
            await $0.load()
        }
    }

    @discardableResult
    func setToday(_ today: LocalDate) -> Task<Void, Never> {
        state.submodels.draft.setToday(today)
        input.today = today
        return prepareDraft()
    }

    func select(_ tab: MainModel.Tab) {
        state.tabs.select(tab)
    }

    func changeScene(to phase: ForegroundReturn.Phase) {
        if state.foreground.receive(phase) {
            state.round.restart()
        }
    }

    func hideTabNotices() {
        state.notices.nextRound()
    }
}

extension MainModel {
    func finishWarmingEntry() {
        guard state.entry.isWarming else {
            return
        }

        state.entry.finishWarming()
    }

    func startReceipt() {
        state.entry.startReceipt()
    }

    func replaceDraft(with draft: EntryModel) {
        state.entry.clearReceipt()
        state.submodels.draft = draft
    }
}

private extension MainModel {
    static func tab(for screen: LaunchScreen) -> Tab {
        switch screen {
        case .home, .entry: .home
        case .records: .records
        case .review: .review
        case .assets: .assets
        }
    }

    func closeSheet() async {
        state.presented.sheet.closeAll()
        try? await Task.sleep(for: dependencies.closeDelay)
    }

    func templateSheet(_ id: EntryTemplate.ID) async -> Sheet? {
        let templates = await (try? dependencies.parts.database.templates()) ?? []

        return templates
            .first { $0.id == id }
            .map { .template($0) }
    }
}
