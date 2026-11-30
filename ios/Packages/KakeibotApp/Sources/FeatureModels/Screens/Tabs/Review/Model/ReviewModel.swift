import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class ReviewModel: ScreenModel {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        today: LocalDate
    ) {
        let state = State(wait: parts.wait)
        let input = Input(today: today, checkTime: parts.clock.now)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = parts
    }
}

extension ReviewModel {
    struct ClosingKey: Hashable {
        let period: ReviewPeriod
        let budgets: [Budget]
        let carryoverFrom: YearMonth?
    }
}

public extension ReviewModel {
    static let loadFailedMessage = "記録を読めませんでした"

    internal static let storeReviewEntries = 10

    func choose(
        _ id: Entry.ID,
        in share: Share
    ) {
        let isRecurring = share.id == .recurring

        if isRecurring,
           let recurringId = output.recurringId(of: id) {
            open(afterSheet: .recurring(recurringId))
        } else {
            open(afterSheet: .entry(id))
        }
    }

    func run() async {
        await loadSelection()

        let database = dependencies.database

        await observeAll([
            {
                await self.observe(
                    database.entryListUpdates(),
                    into: \.input.list
                )
            },
            {
                await self.observe(database.budgetUpdates(), into: \.input.budgets)
            },
            {
                await self.observe(database.stampBookUpdates(), into: \.input.stampBook)
            },
            {
                await self.observe(database.noSpendDayUpdates(), into: \.input.noSpendDays)
            },
            {
                await self.observe(database.recurringUpdates(), into: \.input.recurrings)
            },
            {
                await self.observe(
                    database.settingUpdates(.monthStartDay),
                    into: \.input.monthStartDay
                )
            },
            {
                await self.observe(
                    database.settingUpdates(.budgetCarryoverFrom),
                    into: \.input.carryoverFrom
                )
            },
            {
                await self.observe(database.settingUpdates(.weekStart), into: \.input.weekStart)
            }
        ])
    }

    func loadSelection() async {
        do {
            input.scale = try await dependencies.database.setting(.reviewScale)
            input.kind = try await dependencies.database.setting(.reviewKind)
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func setScale(_ scale: ReviewPeriod.Scale) {
        let scales = ReviewPeriod.Scale.allCases
        let from = scales.firstIndex(of: input.scale) ?? 0
        let to = scales.firstIndex(of: scale) ?? 0

        restart(movingForward: to > from)
        input.scale = scale
    }

    func setKind(_ kind: ReviewKind) {
        input.kind = kind
    }

    func saveSelection() async {
        do {
            try await dependencies.database.setSetting(.reviewScale, to: input.scale)
            try await dependencies.database.setSetting(.reviewKind, to: input.kind)
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
        }
    }

    func refreshStoreReviewCard() async {
        let isClosed = await (try? dependencies.database.setting(.storeReviewCardClosed)) ?? true
        let count = await (try? dependencies.database.entryHistory().count) ?? 0

        input.isStoreReviewClosed = isClosed
        input.historyCount = count
    }

    func closeStoreReviewCard() async {
        input.isStoreReviewClosed = true
        try? await dependencies.database.setSetting(.storeReviewCardClosed, to: true)
    }

    func openStoreReview() async {
        await closeStoreReviewCard()
        try? await dependencies.database.setSetting(.storeReviewOpened, to: true)
    }

    func open(afterSheet opening: ReviewModel.Opening) {
        state.presented.pending = opening
        state.presented.analysisShare.closeAll()
        state.presented.sheet.closeAll()
    }

    func takePending() -> ReviewModel.Opening? {
        guard let pending = state.presented.pending else {
            return nil
        }

        state.presented.pending = nil

        return pending
    }

    func move(by count: Int) {
        guard state.cursor.canMove(by: count) else {
            return
        }

        state.cursor.move(by: count)
    }

    func moveToCurrent() {
        guard state.cursor.offset < 0 else {
            return
        }

        state.cursor.moveToCurrent()
    }
}

extension ReviewModel {
    static let closingRows = 3
    static let streakLimit = 120

    func restart(movingForward isMovingForward: Bool) {
        state.cursor.restart(movingForward: isMovingForward)
    }
}

private extension ReviewModel {
    static let saveFailedMessage = "保存できませんでした"
}

public extension ReviewModel.Output {
    var showsStoreReviewCard: Bool {
        !input.isStoreReviewClosed && input.historyCount >= ReviewModel.storeReviewEntries
    }

    var closingContent: ReviewClosing.Content {
        let key = ReviewModel.ClosingKey(
            period: period,
            budgets: input.budgets,
            carryoverFrom: input.carryoverFrom
        )

        return closingContents.value(for: key) {
            makeClosingContent()
        }
    }
}

private extension ReviewModel.Output {
    var budgetStreak: Int {
        var count = 0
        var current = period

        while count < ReviewModel.streakLimit,
              let limit = budgetLimit(of: current),
              ReviewSummary(entries: entries, in: current.range).expense.total <= limit {
            count += 1
            current = current.previous
        }

        return count
    }

    func makeClosingContent() -> ReviewClosing.Content {
        let history = (1...ReviewModel.averagePeriods).map { period.adding(-$0).range }
        let compare = ReviewCompare(entries: entries, in: period.range, history: history)
        let spent = ReviewSummary(entries: entries, in: period.range).expense.total
        let previous = period.previous.range
        let hasPrevious = entries.contains { previous.contains($0.date) }
        let previousTotal = ReviewSummary(entries: entries, in: previous).expense.total
        let periods = (0..<ReviewModel.streakLimit).map { period.adding(-$0).range }

        let streak = ReviewStreak(
            entries: entries,
            noSpendDays: input.noSpendDays,
            in: period.range
        )

        let continuing = ReviewStreak.continuing(
            entries: entries,
            noSpendDays: input.noSpendDays,
            periods: periods
        )

        return ReviewClosing.Content(
            scale: input.scale,
            range: period.range,
            weekStart: input.weekStart,
            pace: pace,
            spent: spent,
            previousTotal: hasPrevious ? previousTotal : nil,
            rows: compare.rows.prefix(ReviewModel.closingRows).map { row in
                ReviewClosing.CompareRow(name: categoryName(of: row.categoryId), row: row)
            },
            averagePeriods: compare.periods,
            special: compare.special.map { entry in
                ReviewClosing.Special(
                    date: entry.date,
                    name: entry.memo ?? categoryName(of: entry.categoryId),
                    amount: entry.amount
                )
            },
            streak: streak,
            continuing: continuing,
            budgetStreak: budgetStreak
        )
    }

    func categoryName(of id: EntryCategory.ID?) -> String {
        id.flatMap { input.list.value?.categories[$0]?.name } ?? "未分類"
    }
}

extension ReviewModel: TabScreenModel {
    public var isLoadFailed: Bool {
        input.list.isFailed
    }

    public func setToday(_ today: LocalDate) {
        if input.today != today {
            input.today = today
        }
    }
}
