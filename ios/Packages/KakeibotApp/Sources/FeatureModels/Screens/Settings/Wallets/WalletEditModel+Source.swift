import Core
import Foundation
import Observation
import Store

extension WalletEditModel {
    @MainActor
    struct Source {
        let state: State
        let input: Input
        let output: Output
        let dependencies: ScreenParts

        init(
            state: State,
            input: Input,
            output: Output,
            parts: ScreenParts
        ) {
            self.state = state
            self.input = input
            self.output = output
            self.dependencies = parts
        }
    }
}

extension WalletEditModel.Source: EditFlowSource {
    var isEditing: Bool {
        input.editingId != nil
    }

    var isChanged: Bool {
        input.baseline.map { $0 != output.draft } ?? false
    }

    var problem: String? {
        output.draft.problems.first?.message
    }

    var isHidden: Bool {
        input.isHidden
    }

    var asksBeforeHiding: Bool {
        input.totalBalance != 0
    }

    func store() async -> Wallet? {
        do {
            let wallet = try await dependencies.database.save(
                output.draft,
                editing: input.editingId,
                at: dependencies.clock.now
            )

            guard
                !output.isEditing,
                output.asksPayment
            else {
                return wallet
            }

            state.presented.addedWallet = wallet
            state.presented.paymentStep.show(.asking)

            return wallet
        } catch {
            state.notices.error.show(SettingsEditMessage.saveFailed, for: error)
            return nil
        }
    }

    func keepsOpen(after saved: Wallet) -> Bool {
        state.presented.addedWallet?.id == saved.id
    }

    func storeHidden(_ isHidden: Bool) async throws {
        guard let editingId = input.editingId else {
            return
        }

        try await dependencies.database.setHidden(
            editingId,
            isHidden: isHidden,
            at: dependencies.clock.now
        )

        input.isHidden = isHidden
    }

    func remove() async throws -> Deletion? {
        guard let editingId = input.editingId else {
            return nil
        }

        return try await dependencies.database.deleteWallet(
            editingId,
            at: dependencies.clock.now
        )
    }

    func hideFailedMessage(for error: any Error) -> String {
        switch error as? AppDatabase.WalletWriteError {
        case .lastShownWallet: AppDatabase.WalletWriteError.lastShownMessage
        default: SettingsEditMessage.saveFailed
        }
    }

    func deleteFailedMessage(for error: any Error) -> String {
        switch error as? AppDatabase.WalletWriteError {
        case .hasEntries: AppDatabase.WalletWriteError.hasEntriesMessage
        case .lastShownWallet: AppDatabase.WalletWriteError.lastShownDeleteMessage
        default: SettingsEditMessage.deleteFailed
        }
    }
}
