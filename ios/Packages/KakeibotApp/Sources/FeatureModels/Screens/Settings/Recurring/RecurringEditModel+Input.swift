import Core
import Foundation
import Observation
import Store

public extension RecurringEditModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var options: EntryOptions?
        public internal(set) var cardBills: [Recurring] = []
        public internal(set) var loanBalances: [Wallet.ID: Int] = [:]
        public internal(set) var authorization: NotificationAuthorization = .allowed
        public internal(set) var baseline: RecurringDraft?
        public internal(set) var isHidden = false

        public let today: LocalDate
        public let editingId: Recurring.ID?

        var generatedUntil: LocalDate?
        var permission = NotificationPermission.allowed

        let paidWallet: Wallet.ID?

        init(
            today: LocalDate,
            editingId: Recurring.ID?,
            paidWallet: Wallet.ID?
        ) {
            self.today = today
            self.editingId = editingId
            self.paidWallet = paidWallet
        }
    }
}
