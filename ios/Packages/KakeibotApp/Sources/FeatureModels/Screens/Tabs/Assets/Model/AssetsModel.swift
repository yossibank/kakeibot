import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class AssetsModel: ScreenModel {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: ScreenParts
    let runtime: Runtime

    public init(
        parts: ScreenParts,
        today: LocalDate
    ) {
        let latest = AssetsSummary.Input(today: today)
        let state = State(wait: parts.wait)
        let input = Input(summary: AssetsSummary(latest))

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = parts
        self.runtime = Runtime(latest: latest)
    }
}

extension AssetsModel {
    @MainActor
    final class Runtime {
        var refresh: Task<Void, Never>?
        var latest: AssetsSummary.Input

        init(latest: AssetsSummary.Input) {
            self.latest = latest
        }
    }
}

public extension AssetsModel {
    static let monthCount = AssetsSummary.Input.monthCount
    static let loadFailedMessage = "残高を読めませんでした"

    func setToday(_ today: LocalDate) {
        guard today != runtime.latest.today else {
            return
        }

        runtime.latest.today = today
        refreshLater()
    }

    func newWalletModel(kind: Wallet.Kind) -> WalletEditModel {
        WalletEditModel(
            parts: dependencies,
            kind: kind
        )
    }

    func adjustModel(for row: WalletRow) -> AssetsAdjustmentModel {
        AssetsAdjustmentModel(
            parts: dependencies,
            wallet: row.wallet,
            icon: row.icon,
            balance: row.balance,
            today: output.today
        )
    }

    func refundModel(for row: EntryRowItem) -> AssetsRefundModel {
        AssetsRefundModel(
            parts: dependencies,
            row: row,
            wallets: output.rows.map(\.wallet).filter { $0.kind.role == .onHand },
            today: output.today
        )
    }

    func run() async {
        defer {
            stopRefresh()
        }

        await observeAll([
            {
                await self.observe()
            },
            {
                await self.observeMonthStartDay()
            },
            {
                await self.observeRecurrings()
            },
            {
                await self.observe(
                    self.dependencies.database.rewardBankUpdates(),
                    into: \.input.rewardBank
                )
            }
        ])
    }

    func load() async {
        do {
            let list = try await dependencies.database.entryList()

            input.list = .loaded(list)
            runtime.latest.list = list
            runtime.latest.recurrings = try await dependencies.database.recurrings()
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }

        await refresh()
    }

    func present(_ sheet: AssetsModel.Sheet) {
        if sheet == .reward {
            state.presented.reward = AssetsModel.RewardSheet()
            state.presented.rewardChild.closeAll()
        }

        state.presented.sheet.show(sheet)
    }

    func editGoal(_ goal: RewardGoal?) {
        state.presented.rewardChild.show(.goal(AssetsModel.GoalTarget(goal: goal)))
    }

    func toggleGuide() {
        state.presented.reward.isGuideOpen.toggle()
    }

    func open(afterSheet opening: AssetsModel.Opening) {
        state.presented.pending = opening
    }

    func takePending() -> AssetsModel.Opening? {
        guard let pending = state.presented.pending else {
            return nil
        }

        state.presented.pending = nil

        return pending
    }
}

private extension AssetsModel {
    func refreshLater() {
        guard state.refresh.request() else {
            return
        }

        runtime.refresh = Task { [weak self] in
            await self?.drainRefresh()

            if !Task.isCancelled {
                self?.runtime.refresh = nil
            }
        }
    }

    func refresh() async {
        guard state.refresh.request() else {
            return
        }

        await drainRefresh()

        if Task.isCancelled {
            state.refresh.stop()
        }
    }

    func drainRefresh() async {
        while !Task.isCancelled, state.refresh.next() {
            let summary = await AssetsSummary.make(runtime.latest)

            guard !Task.isCancelled else {
                return
            }

            input.summary = summary
            state.fields.billPage = BillPage.clamped(state.fields.billPage, in: summary.billPages)
        }
    }

    func stopRefresh() {
        guard let refresh = runtime.refresh else {
            return
        }

        refresh.cancel()
        runtime.refresh = nil
        state.refresh.stop()
    }

    func observe() async {
        await observe(dependencies.database.entryListUpdates(), into: \.input.list) { list in
            runtime.latest.list = list
            refreshLater()
        }
    }

    func observeRecurrings() async {
        await observe(
            dependencies.database.recurringUpdates(),
            failure: Self.loadFailedMessage
        ) { recurrings in
            runtime.latest.recurrings = recurrings
            refreshLater()
        }
    }

    func observeMonthStartDay() async {
        await observe(
            dependencies.database.settingUpdates(.monthStartDay),
            failure: Self.loadFailedMessage
        ) { startDay in
            runtime.latest.monthStartDay = startDay
            refreshLater()
        }
    }
}

extension AssetsModel: TabScreenModel {
    public var isLoadFailed: Bool {
        input.list.isFailed
    }
}
