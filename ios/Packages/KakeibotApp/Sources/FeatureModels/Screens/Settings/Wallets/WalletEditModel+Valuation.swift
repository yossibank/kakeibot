import Core
import Foundation
import Observation
import Store

public extension WalletEditModel {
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

    func pressValuation(_ key: AmountCalculator.Key) {
        state.submodels.valuation.press(key)
    }
}
