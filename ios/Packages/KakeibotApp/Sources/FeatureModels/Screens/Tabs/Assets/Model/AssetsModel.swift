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
    let runtime = Runtime()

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

public extension AssetsModel {
    struct Fields: ScreenEditable {
        public var billPage = 0
    }

    struct Presented: ScreenEditable {
        public var sheet = Shown<Sheet>()
        public var rewardChild = Shown<RewardChild>()

        public internal(set) var reward = RewardSheet()
        public internal(set) var pending: Opening?
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice
        public let bought: UndoNotice<RewardGoal.ID>

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
            self.bought = UndoNotice(wait: wait)
        }
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var fields = Fields()
        public var presented = Presented()

        public let notices: Notices

        public internal(set) var refresh = RefreshGate()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }

    @MainActor
    @Observable
    final class Input {
        public internal(set) var list: Loadable<EntryList> = .loading
        public internal(set) var rewardBank: RewardBank?

        var summary: AssetsSummary

        @ObservationIgnored var latest: AssetsSummary.Input

        init(today: LocalDate) {
            let latest = AssetsSummary.Input(today: today)

            self.latest = latest
            self.summary = AssetsSummary(latest)
        }
    }

    @MainActor
    internal final class Runtime {
        var refresh: Task<Void, Never>?
    }
}

public extension AssetsModel {
    static let monthCount = AssetsSummary.Input.monthCount
    static let loadFailedMessage = "残高を読めませんでした"

    func setToday(_ today: LocalDate) {
        guard today != input.latest.today else {
            return
        }

        input.latest.today = today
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
            balance: row.balance,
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
            input.latest.list = list
            input.latest.recurrings = try await dependencies.database.recurrings()
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }

        await refresh()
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
            let summary = await AssetsSummary.make(input.latest)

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
            input.latest.list = list
            refreshLater()
        }
    }

    func observeRecurrings() async {
        await observe(
            dependencies.database.recurringUpdates(),
            failure: Self.loadFailedMessage
        ) { recurrings in
            input.latest.recurrings = recurrings
            refreshLater()
        }
    }

    func observeMonthStartDay() async {
        await observe(
            dependencies.database.settingUpdates(.monthStartDay),
            failure: Self.loadFailedMessage
        ) { startDay in
            input.latest.monthStartDay = startDay
            refreshLater()
        }
    }
}

extension AssetsModel: TabScreenModel {
    public var isLoadFailed: Bool {
        input.list.isFailed
    }
}
