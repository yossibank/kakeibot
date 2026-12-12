import Core
import Observation

public extension AssetsRefundModel {
    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    struct Fields: ScreenEditable {
        public var walletId: Wallet.ID?
        public var date: LocalDate
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var fields: Fields

        public let notices: Notices

        init(
            walletId: Wallet.ID?,
            date: LocalDate,
            wait: ScreenWait
        ) {
            self.fields = Fields(walletId: walletId, date: date)
            self.notices = Notices(wait: wait)
        }
    }
}
