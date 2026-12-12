import Core
import Foundation
import Observation
import Store

public extension EntryModel {
    @discardableResult
    func save() async -> EntryChange? {
        guard let change = await store() else {
            return nil
        }

        beginClosing()
        state.outcome.send(.closed(change))

        return change
    }

    @discardableResult
    func saveAndContinue() async -> EntryChange? {
        guard let change = await store() else {
            return nil
        }

        await startNext()
        state.outcome.send(.continued(change))

        return change
    }

    func startNext() async {
        clearForNext()

        do {
            try await loadHistory()
        } catch {
            report(error)
        }

        input.baseline = output.snapshot
        state.closing.cancel()
    }

    func recordAgain() async {
        state.fields.filled.voice = nil
        input.editingId = nil
        input.original = nil
        input.originalFee = nil
        state.keypad.feeCalculator = AmountCalculator()
        state.keypad.refundCalculator = AmountCalculator()
        state.fields.filled.templateId = nil
        updateToday()
        setDate(input.today)
        state.submodels.payment.setBillMonth(nil)
        state.submodels.items.clear()
        state.keypad.target = .amount

        if [.fee, .refund].contains(state.presented.screen.deck) {
            place(.amount)
        }

        if !output.payment.wallets.contains(where: { $0.id == state.payment.walletId }) {
            setWallet(output.payment.wallets.first?.id)
        }

        if !output.payment.wallets.contains(where: { $0.id == state.payment.toWalletId }) {
            setDestination(nil)
        }

        if state.fields.type == .transfer {
            chooseDestination()
        } else if !output.categories.contains(where: { $0.id == state.category.id }) {
            setCategory(output.categories.first?.id)
        }

        let tagId = state.category.tagId

        if !output.tags.contains(where: { $0.id == tagId && $0.archivedAt == nil }) {
            state.category.tagId = nil
        }

        do {
            try await loadHistory()
        } catch {
            report(error)
        }

        input.baseline = output.snapshot
        state.closing.cancel()
        state.notices.error.inform(Self.recordAgainMessage)
        state.outcome.send(.categoryMoved)
    }

    @discardableResult
    func delete() async -> EntryChange? {
        guard
            let original = input.original,
            !state.task.isRunning,
            !state.closing.hasBegun
        else {
            return nil
        }

        do {
            let database = dependencies.database

            let (items, refunds, deleted) = try await state.task.attempt {
                let items = try await database.entryItems(of: original.id)
                let refunds = try await database.refunds(of: [original.id])

                let deleted = try await database.deleteEntry(
                    original.id,
                    at: dependencies.clock.now
                )

                return (items, refunds, deleted)
            }

            let title = output.label(for: original)

            let change = EntryChange(
                kind: .deleted,
                entry: original,
                label: title,
                fee: deleted.first { $0.transferId == original.id },
                items: items,
                refunds: refunds
            )

            beginClosing()
            state.outcome.send(.closed(change))

            return change
        } catch {
            report(error)
            return nil
        }
    }
}

extension EntryModel {
    func startNew() {
        setCategory(output.categories.first?.id)
        setWallet(output.usualWalletId)

        if state.fields.type == .transfer {
            chooseDestination()
        }
    }
}

private extension EntryModel {
    func store() async -> EntryChange? {
        guard
            !state.task.isRunning,
            !state.closing.hasBegun,
            let draft = output.draft
        else {
            return nil
        }

        do {
            return try await state.task.attempt {
                try await store(draft)
            }
        } catch {
            report(error)
            return nil
        }
    }

    func store(_ draft: EntryDraft) async throws -> EntryChange {
        let database = dependencies.database
        let editingIds = [input.editingId].compactMap(\.self)
        let refunds = try await database.refunds(of: editingIds)

        let saved = try await database.saveEntryResult(
            draft,
            editing: input.editingId,
            at: dependencies.clock.now
        )

        let entry = saved.entry

        await finishReceipt()

        let fee = try await database.fee(of: entry.id)
        let title = output.label(for: entry)

        let kind: EntryChange.Kind = if let original = input.original {
            .edited(previous: original, previousFee: input.originalFee)
        } else {
            .recorded
        }

        return EntryChange(
            kind: kind,
            entry: entry,
            label: title,
            fee: fee,
            clearedNoSpendDays: saved.clearedNoSpendDays,
            refunds: refunds
        )
    }
}
