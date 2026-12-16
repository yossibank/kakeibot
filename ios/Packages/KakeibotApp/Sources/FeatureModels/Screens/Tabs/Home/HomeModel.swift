import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class HomeModel: ScreenModel {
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

public extension HomeModel {
    nonisolated static let recentLimit = 5

    static let loadFailedMessage = "記録を読めませんでした"

    func run() async {
        await loadTemplateOrder()
        await loadHomeLayout()

        await observeAll(recordObservations + settingObservations + [
            {
                await self.observe(
                    self.dependencies.database.stampBookUpdates(),
                    into: \.input.stampBook
                )
            },
            {
                await self.observe(
                    self.dependencies.database.rewardBankUpdates(),
                    into: \.input.rewardBank
                )
            },
            {
                await self.observeSyncStatus()
            }
        ])
    }

    func load() async {
        do {
            input.list = try await .loaded(dependencies.database.entryList())
            input.recurrings = try await dependencies.database.recurrings()
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func loadTemplateOrder() async {
        do {
            input.templateOrder = try await dependencies.database.setting(.templateOrder)
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func setTemplateOrder(_ order: TemplateOrder) async {
        input.templateOrder = order

        do {
            try await dependencies.database.setSetting(.templateOrder, to: order)
        } catch {
            state.notices.error.show(Self.orderSaveFailedMessage, for: error)
        }
    }

    func hide(_ section: HomeSection) async {
        var layout = output.homeLayout

        layout.setHidden(section, true)
        input.homeSections = layout.order
        input.homeHiddenSections = layout.hidden

        do {
            try await dependencies.database.setSetting(.homeSections, to: layout.order)
            try await dependencies.database.setSetting(.homeHiddenSections, to: layout.hidden)
        } catch {
            state.notices.error.show(Self.layoutSaveFailedMessage, for: error)
        }
    }

    func record(_ item: PeriodRecurring) async {
        do {
            try await dependencies.database.recordRecurring(
                item.recurring.id,
                on: item.date,
                at: dependencies.clock.now
            )
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
        }
    }

    @discardableResult
    func record(_ template: EntryTemplate) async -> EntryChange? {
        do {
            let recordable = try await dependencies.database.entryDraft(
                for: template,
                on: input.today
            )

            guard let draft = recordable else {
                return nil
            }

            let saved = try await dependencies.database.saveEntryResult(
                draft,
                at: dependencies.clock.now
            )

            let change = EntryChange(
                kind: .recorded,
                entry: saved.entry,
                label: template.name,
                clearedNoSpendDays: saved.clearedNoSpendDays
            )

            state.outcome.send(change)

            return change
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
            return nil
        }
    }

    func pickStampDay(_ date: LocalDate) {
        state.pendingDay.pick(date)
        state.presented.stamp.closeAll()
    }

    func takePendingDay() -> LocalDate? {
        guard state.pendingDay.date != nil else {
            return nil
        }

        return state.pendingDay.take()
    }

    func customize(_ item: SetupItem) {
        state.presented.customized = item
    }

    func finishCustomizing() {
        guard let customized = state.presented.customized else {
            return
        }

        state.presented.customized = nil
        state.presented.glow.show(customized)
    }
}

private extension HomeModel {
    static let saveFailedMessage = "記録できませんでした"
    static let orderSaveFailedMessage = "並べ順を保存できませんでした"
    static let layoutSaveFailedMessage = "設定を保存できませんでした"

    var recordObservations: [@MainActor @Sendable () async -> Void] {
        [
            {
                await self.observe(
                    self.dependencies.database.entryListUpdates(),
                    into: \.input.list
                )
            },
            {
                await self.observe(
                    self.dependencies.database.templateUpdates(),
                    into: \.input.allTemplates
                )
            },
            {
                await self.observe(
                    self.dependencies.database.budgetUpdates(),
                    into: \.input.budgets
                )
            },
            {
                await self.observe(
                    self.dependencies.database.recurringUpdates(),
                    into: \.input.recurrings
                )
            }
        ]
    }

    var settingObservations: [@MainActor @Sendable () async -> Void] {
        [
            {
                await self.observe(
                    self.dependencies.database.settingUpdates(.monthStartDay),
                    into: \.input.monthStartDay
                )
            },
            {
                await self.observe(
                    self.dependencies.database.settingUpdates(.budgetCarryoverFrom),
                    into: \.input.carryoverFrom
                )
            },
            {
                await self.observe(
                    self.dependencies.database.settingUpdates(.weekStart),
                    into: \.input.weekStart
                )
            },
            {
                await self.observe(
                    self.dependencies.database.settingUpdates(.homeSections),
                    into: \.input.homeSections
                )
            },
            {
                await self.observe(
                    self.dependencies.database.settingUpdates(.homeHiddenSections),
                    into: \.input.homeHiddenSections
                )
            }
        ]
    }

    func loadHomeLayout() async {
        do {
            input.homeSections = try await dependencies.database.setting(.homeSections)
            input.homeHiddenSections = try await dependencies.database.setting(.homeHiddenSections)
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func observeSyncStatus() async {
        do {
            for try await status in dependencies.database.syncStatusUpdates() {
                input.syncStatus = status
            }
        } catch {
            input.syncStatus = .off
        }
    }
}

extension HomeModel: TabScreenModel {
    public var isLoadFailed: Bool {
        false
    }

    public func setToday(_ today: LocalDate) {
        if input.today != today {
            input.today = today
        }
    }
}
