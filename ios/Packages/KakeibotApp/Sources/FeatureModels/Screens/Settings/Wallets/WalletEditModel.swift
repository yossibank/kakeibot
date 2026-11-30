import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class WalletEditModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output
    public let flow: EditFlow<Wallet>

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        editing id: Wallet.ID? = nil,
        kind: Wallet.Kind = .cash
    ) {
        let state = State(kind: kind, wait: parts.wait)
        let input = Input(editingId: id)
        let output = Output(input: input, state: state)
        let source = Source(state: state, input: input, output: output, parts: parts)

        self.state = state
        self.input = input
        self.output = output
        self.flow = EditFlow(source: source)
        self.dependencies = parts

        input.baseline = output.draft
    }
}

public extension WalletEditModel {
    static func glyph(for kind: Wallet.Kind) -> Icon.Glyph {
        switch kind {
        case .cash: .cash
        case .bank: .bank
        case .card: .card
        case .emoney: .walletPass
        case .point: .coin
        case .other: .other
        case .investment: .invest
        case .loan: .contract
        }
    }

    func startValuation() {
        state.submodels.valuation = AmountCalculator(amount: max(input.balance, 0))
    }

    @discardableResult
    func saveValuation() async -> Bool {
        guard let editingId = input.editingId else {
            return false
        }

        let amount = state.submodels.valuation.amount

        do {
            try await dependencies.database.saveValuation(
                amount,
                of: editingId,
                on: dependencies.clock.today,
                at: dependencies.clock.now
            )

            await loadBalance()
            state.presented.panel.close(.valuation)

            return true
        } catch {
            state.notices.error.show(SettingsEditMessage.saveFailed, for: error)
            return false
        }
    }

    @discardableResult
    func deleteValuation(_ id: Valuation.ID) async -> Deletion? {
        do {
            let deletion = try await dependencies.database.deleteValuation(id)

            await loadBalance()

            if let deletion {
                state.notices.valuationDeletion.show(deletion)
            } else {
                state.notices.valuationDeletion.dismiss()
            }

            return deletion
        } catch {
            state.notices.error.show(SettingsEditMessage.deleteFailed, for: error)
            state.notices.valuationDeletion.dismiss()
            return nil
        }
    }

    func restore(_ deletion: Deletion) async {
        do {
            try await dependencies.database.restore(deletion)
            await loadBalance()
        } catch {
            state.notices.error.show(Self.restoreFailedMessage, for: error)
        }
    }

    func loadBalance() async {
        guard let editingId = input.editingId else {
            return
        }

        do {
            let list = try await dependencies.database.entryList()

            guard let wallet = list.wallets[editingId] else {
                return
            }

            apply(list, to: wallet)
            try await refreshLock(of: wallet, in: list)
            input.baseline?.recordedKind = input.recordedKind
            input.baseline?.hasValuations = input.hasValuations
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func load() async {
        guard let editingId = input.editingId else {
            return
        }

        do {
            let list = try await dependencies.database.entryList()

            guard
                let wallet = list.wallets[editingId],
                let icon = list.icons[wallet.iconId]
            else {
                state.notices.error.show(Self.loadFailedMessage)
                return
            }

            let stored = WalletDraft(wallet, icon: icon)

            state.apply(stored)
            apply(list, to: wallet)
            try await refreshLock(of: wallet, in: list)
            input.isHidden = wallet.archivedAt != nil
            input.baseline = output.draft
            await loadPayment()
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func loadPayment() async {
        guard let editingId = input.editingId else {
            return
        }

        do {
            input.payment = try await dependencies.database.recurrings().first { recurring in
                recurring.type == .transfer && recurring.toWalletId == editingId
            }
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func paymentModel() -> RecurringEditModel {
        RecurringEditModel(
            parts: dependencies,
            today: dependencies.clock.today,
            editing: input.payment?.id,
            paying: state.presented.addedWallet?.id ?? input.editingId
        )
    }

    @discardableResult
    func save() async -> Wallet? {
        await source.store()
    }

    func finishAddedWallet() {
        guard let wallet = state.presented.addedWallet else {
            return
        }

        flow.finish(saved: wallet)
    }

    func setNegative(_ isNegative: Bool) {
        state.setNegative(isNegative)
    }

    func setKind(_ kind: Wallet.Kind) {
        state.setKind(kind)
    }

    func press(_ key: AmountCalculator.Key) {
        state.press(key)
    }

    func pressValuation(_ key: AmountCalculator.Key) {
        state.pressValuation(key)
    }

    func pressLoanAmount(_ key: AmountCalculator.Key) {
        state.pressLoanAmount(key)
    }
}

extension WalletEditModel {
    static let defaultColor = "#C9A465"

    var source: Source {
        Source(state: state, input: input, output: output, parts: dependencies)
    }

    static func hasEntries(
        of wallet: Wallet,
        in list: EntryList
    ) -> Bool {
        list.entries.contains { entry in
            entry.walletId == wallet.id || entry.toWalletId == wallet.id
        }
    }
}

private extension WalletEditModel {
    static let loadFailedMessage = "口座を読めませんでした"
    static let restoreFailedMessage = "元に戻せませんでした"

    static func hasRecords(
        of wallet: Wallet,
        in list: EntryList,
        recurrings: [Recurring]
    ) -> Bool {
        let hasEntries = Self.hasEntries(of: wallet, in: list)
        let hasValuations = list.valuations.contains { $0.walletId == wallet.id }

        let hasRecurrings = recurrings.contains { recurring in
            recurring.walletId == wallet.id || recurring.toWalletId == wallet.id
        }

        return hasEntries || hasValuations || hasRecurrings
    }

    func refreshLock(
        of wallet: Wallet,
        in list: EntryList
    ) async throws {
        let recurrings = try await dependencies.database.recurrings(includingHidden: true)
        let hasRecords = Self.hasRecords(of: wallet, in: list, recurrings: recurrings)
        let hasOwnValuations = list.valuations.contains { $0.walletId == wallet.id }

        let locked = output.draft.locked(
            by: wallet,
            hasRecords: hasRecords,
            hasValuations: hasOwnValuations
        )

        input.recordedKind = locked.recordedKind
        input.hasValuations = locked.hasValuations
        input.hasEntries = Self.hasEntries(of: wallet, in: list)
    }

    func apply(
        _ list: EntryList,
        to wallet: Wallet
    ) {
        input.balance = list.balance(of: wallet, through: dependencies.clock.today)
        input.totalBalance = list.balance(of: wallet)

        input.valuations = list.valuations
            .filter { $0.walletId == wallet.id }
            .sorted { $0.date > $1.date }
    }
}
