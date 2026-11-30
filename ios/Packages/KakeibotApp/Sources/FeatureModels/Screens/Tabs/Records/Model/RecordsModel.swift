import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class RecordsModel: ScreenModel {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        today: LocalDate
    ) {
        let state = State(month: today.yearMonth, wait: parts.wait)
        let input = Input(today: today)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = parts
    }
}

public extension RecordsModel {
    func open(_ date: LocalDate) {
        open(date, in: date.periodMonth(startingOn: input.monthStartDay))
        input.layout = .calendar
    }

    func openCurrentMonth() {
        openMonth(output.currentMonth)
    }

    func loadLayout() async {
        do {
            input.layout = try await dependencies.database.setting(.recordsLayout)
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func chooseLayout(_ layout: RecordsLayout) {
        input.layout = layout
    }

    func saveLayout() async {
        do {
            try await dependencies.database.setSetting(.recordsLayout, to: input.layout)
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
        }
    }

    func load() async {
        do {
            input.list = try await .loaded(dependencies.database.entryList())
            input.recurrings = try await dependencies.database.recurrings()
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func run() async {
        await loadLayout()

        await observeAll([
            {
                await self.observe(
                    self.dependencies.database.entryListUpdates(),
                    into: \.input.list
                )
            },
            {
                await self.observe(
                    self.dependencies.database.noSpendDayUpdates(),
                    into: \.input.noSpendDays
                )
            },
            {
                await self.observe(
                    self.dependencies.database.stampBookUpdates(),
                    into: \.input.stampBook
                )
            },
            {
                await self.observe(
                    self.dependencies.database.shelfIconListUpdates(),
                    into: \.input.stampShelf
                )
            },
            {
                await self.observe(
                    self.dependencies.database.rewardBankUpdates(),
                    into: \.input.rewardBank
                )
            },
            {
                await self.observe(
                    self.dependencies.database.recurringUpdates(),
                    into: \.input.recurrings
                )
            },
            {
                await self.observe(
                    self.dependencies.database.settingUpdates(.weekStart),
                    into: \.input.weekStart
                )
            },
            {
                await self.observeMonthStartDay()
            },
            {
                await self.observe(
                    self.dependencies.database.settingUpdates(.recentSearches),
                    into: \.input.recentSearches
                )
            }
        ])
    }

    func stamp(
        _ icon: Icon,
        on date: LocalDate
    ) async {
        do {
            try await dependencies.database.stamp(icon.id, on: date, at: dependencies.clock.now)
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
        }
    }

    func removeStamp(on date: LocalDate) async {
        do {
            try await dependencies.database.removeStamp(on: date)
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
        }
    }

    func stampEditModel() -> StampEditModel {
        StampEditModel(parts: dependencies)
    }

    func toggleNoSpendDay(on date: LocalDate) async {
        do {
            if input.noSpendDays.contains(date) {
                try await dependencies.database.unmarkNoSpendDay(date)
            } else {
                try await dependencies.database.markNoSpendDay(date, at: dependencies.clock.now)
            }
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
        }
    }

    func present(_ panel: RecordsModel.Panel) {
        state.presented.adding.closeAll()

        if panel == .filter {
            state.fields.filterTab = .expense
        }

        state.presented.panel.show(panel)
    }

    func finishAddingMark() {
        if state.presented.adding.isShowing(.mark) {
            state.presented.adding.close(.mark)
        }
    }

    func closeMarkMenu() {
        if state.markMenuDate != nil {
            state.presented.panel.closeAll()
        }
    }

    func head(forward isForward: Bool) {
        if state.cursor.isMovingForward != isForward {
            state.cursor.head(forward: isForward)
        }
    }

    func move(months: Int) {
        state.cursor.move(by: months)
        state.fields.selectedDate = nil
    }

    func requestDelete(
        _ ids: [Entry.ID],
        delete: ([Entry.ID]) -> Void
    ) {
        guard ids.count >= RecordsModel.confirmDeleteThreshold else {
            delete(ids)
            return
        }

        state.presented.pendingDeleteIDs = ids
        state.presented.prompt.show(.delete)
    }

    func confirmDelete(delete: ([Entry.ID]) -> Void) {
        let ids = state.presented.pendingDeleteIDs
        cancelDelete()
        delete(ids)
    }

    func cancelDelete() {
        state.presented.pendingDeleteIDs = []
        state.presented.prompt.close(.delete)
    }
}

extension RecordsModel {
    public static let loadFailedMessage = "記録を読めませんでした"

    static let saveFailedMessage = "保存できませんでした"
    static let confirmDeleteThreshold = 10
    static let clearedSearchesDuration: Duration = .seconds(5)

    func open(
        _ date: LocalDate,
        in month: YearMonth
    ) {
        closeSearch()
        state.cursor.show(month)
        state.fields.selectedDate = date
    }

    func openMonth(_ month: YearMonth) {
        closeSearch()
        state.cursor.show(month)
        state.fields.selectedDate = nil
    }

    func setMonth(_ month: YearMonth) {
        state.cursor.show(month)
    }
}

private extension RecordsModel {
    func observeMonthStartDay() async {
        await observe(
            dependencies.database.settingUpdates(.monthStartDay),
            failure: Self.loadFailedMessage
        ) { startDay in
            guard startDay != input.monthStartDay else {
                return
            }

            input.monthStartDay = startDay
            setMonth(input.today.periodMonth(startingOn: startDay))
        }
    }
}

public extension RecordsModel.Output {
    var stampChoices: [Icon] {
        guard let stampShelf = input.stampShelf else {
            return []
        }

        return stampShelf.shelfIcons
            .filter { $0.archivedAt == nil }
            .compactMap { stampShelf.icons[$0.iconId] }
    }

    func stampIcon(on date: LocalDate) -> Icon? {
        input.stampBook?.icon(on: date)
    }

    func canMarkNoSpend(on date: LocalDate) -> Bool {
        date <= input.today && (day(on: date)?.expenseTotal ?? 0) == 0
    }
}

extension RecordsModel: TabScreenModel {
    public var isLoadFailed: Bool {
        input.list.isFailed
    }

    public func setToday(_ today: LocalDate) {
        if input.today != today {
            input.today = today
        }
    }
}
