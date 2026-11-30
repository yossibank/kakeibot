import Core
import Foundation
import Observation
import Store

public extension AssetsModel {
    struct RefreshGate: Equatable, Sendable {
        public private(set) var isRunning = false
        public private(set) var isRequested = false

        public init() {}
    }

    enum EntrySource: Equatable, Sendable {
        case moved(UpcomingBill)
        case unpaid([WalletRow])
    }

    enum Sheet: Equatable, Sendable {
        case reward
        case newGoal
        case newWallet(Wallet.Kind)
        case adjustment(WalletRow)
        case outlook
        case entries(EntrySource)
    }

    enum Opening: Equatable, Sendable {
        case entry(Entry.ID)
        case recurring(Recurring.ID)
    }

    struct GoalTarget: Hashable, Identifiable, Sendable {
        public let goal: RewardGoal?
    }

    enum RewardChild: Hashable, Sendable {
        case goal(GoalTarget)
        case rules
    }

    struct RewardSheet: Equatable, Sendable {
        public internal(set) var isGuideOpen = false
    }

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
}

public extension AssetsModel.RefreshGate {
    mutating func request() -> Bool {
        isRequested = true

        guard !isRunning else {
            return false
        }

        isRunning = true

        return true
    }

    mutating func stop() {
        isRunning = false
    }

    mutating func next() -> Bool {
        guard isRequested else {
            isRunning = false
            return false
        }

        isRequested = false

        return true
    }
}

public extension AssetsModel.GoalTarget {
    var id: RewardGoal.ID? {
        goal?.id
    }
}

public extension AssetsModel.Sheet {
    enum Key: Hashable, Sendable {
        case reward
        case newGoal
        case newWallet(Wallet.Kind)
        case adjustment(Wallet.ID)
        case outlook
        case moved(Recurring.ID)
        case unpaid
    }
}

public extension AssetsModel.State {
    var goalTarget: AssetsModel.GoalTarget? {
        presented.rewardChild.goal
    }

    var isEditingRules: Bool {
        presented.rewardChild.isShowing(.rules)
    }
}

extension AssetsModel.State {
    func present(_ sheet: AssetsModel.Sheet) {
        if sheet == .reward {
            presented.reward = AssetsModel.RewardSheet()
            presented.rewardChild.closeAll()
        }

        presented.sheet.show(sheet)
    }

    func editGoal(_ goal: RewardGoal?) {
        presented.rewardChild.show(.goal(AssetsModel.GoalTarget(goal: goal)))
    }

    func toggleGuide() {
        presented.reward.isGuideOpen.toggle()
    }

    func open(afterSheet opening: AssetsModel.Opening) {
        presented.pending = opening
    }

    func takePending() -> AssetsModel.Opening? {
        guard let pending = presented.pending else {
            return nil
        }

        presented.pending = nil

        return pending
    }
}

extension AssetsModel.Sheet: Identifiable {
    public var id: Key {
        switch self {
        case .reward: .reward
        case .newGoal: .newGoal
        case let .newWallet(kind): .newWallet(kind)
        case let .adjustment(row): .adjustment(row.id)
        case .outlook: .outlook
        case let .entries(.moved(bill)): .moved(bill.id)
        case .entries(.unpaid): .unpaid
        }
    }
}

public extension Shown<AssetsModel.RewardChild> {
    var goal: AssetsModel.GoalTarget? {
        get {
            guard case let .goal(target) = current else {
                return nil
            }

            return target
        }
        set {
            if let newValue {
                show(.goal(newValue))
            } else if goal != nil {
                closeAll()
            }
        }
    }
}
