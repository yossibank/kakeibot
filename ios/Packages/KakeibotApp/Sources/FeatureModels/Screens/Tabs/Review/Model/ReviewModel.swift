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
        let input = Input(today: today)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = parts
    }
}

public extension ReviewModel {
    static let loadFailedMessage = "記録を読めませんでした"

    internal static let storeReviewEntries = 10

    func newReportModel() -> ReviewReportModel {
        ReviewReportModel(review: output, parts: dependencies)
    }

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
