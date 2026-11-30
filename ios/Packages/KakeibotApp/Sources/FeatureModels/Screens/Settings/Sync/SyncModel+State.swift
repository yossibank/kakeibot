import Core
import Foundation
import Observation
import Store

public extension SyncModel {
    enum Offer: Hashable, Sendable {
        case sync
        case share(WalletShare)
    }

    struct Presented: ScreenEditable {
        public var dialog = Shown<Dialog>()
    }

    enum Dialog: Hashable, Sendable {
        case choice(SyncChoice)
        case invitation(WalletShare)
        case opened(WalletShare)
        case leave(JoinedShare)
        case stop(WalletShare)
        case offer(Offer)
    }

    struct SwitchRequest: Equatable, Sendable {
        public private(set) var isOn: Bool?

        public init() {}
    }

    enum Work: Hashable, Sendable {
        case switching
        case sharing(Wallet.ID)
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var presented = Presented()

        public let notices: Notices
        public let task = ModelTask<Work>()

        public internal(set) var request = SwitchRequest()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

public extension SyncModel.Dialog {
    var choice: SyncChoice? {
        guard case let .choice(choice) = self else {
            return nil
        }

        return choice
    }

    var invitation: WalletShare? {
        guard case let .invitation(item) = self else {
            return nil
        }

        return item
    }

    var opened: WalletShare? {
        guard case let .opened(item) = self else {
            return nil
        }

        return item
    }

    var leaving: JoinedShare? {
        guard case let .leave(item) = self else {
            return nil
        }

        return item
    }

    var stopping: WalletShare? {
        guard case let .stop(item) = self else {
            return nil
        }

        return item
    }

    var offer: SyncModel.Offer? {
        guard case let .offer(offer) = self else {
            return nil
        }

        return offer
    }
}

public extension SyncModel.Offer {
    var feature: String {
        switch self {
        case .sync: "端末間の同期"
        case .share: "家族との共有"
        }
    }
}

public extension SyncModel.State {
    var offer: SyncModel.Offer? {
        presented.dialog.current?.offer
    }
}

extension SyncModel.State {
    func closeChoice() {
        if let choice = presented.dialog.current?.choice {
            presented.dialog.close(.choice(choice))
        }
    }
}

public extension SyncModel.SwitchRequest {
    var isPending: Bool {
        isOn != nil
    }

    mutating func ask(_ isOn: Bool) {
        self.isOn = isOn
    }

    mutating func clear() {
        isOn = nil
    }
}

public extension SyncModel.Work {
    var isSharing: Bool {
        if case .sharing = self {
            return true
        }

        return false
    }
}
