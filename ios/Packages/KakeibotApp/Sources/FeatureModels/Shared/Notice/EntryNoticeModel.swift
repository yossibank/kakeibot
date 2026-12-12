import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class EntryNoticeModel: ScreenPerforming {
    public let state: State
    public let output: Output

    let dependencies: ScreenParts

    public init(parts: ScreenParts) {
        let state = State(wait: parts.wait)

        self.state = state
        self.output = Output(state: state)
        self.dependencies = parts
    }
}

public extension EntryNoticeModel {
    func show(_ change: EntryChange) {
        show(.changed(change))
    }

    func undo() async {
        let undone = state.notice

        clear()

        do {
            switch undone {
            case let .changed(change):
                try await undo(change)

            case let .batch(batch):
                let items = batch.kind == .deleted ? batch.items : nil

                try await dependencies.database.restoreEntries(
                    batch.previous,
                    items: items,
                    refunds: batch.refunds,
                    at: dependencies.clock.now
                )

            case .undone, .failed, nil:
                return
            }

            show(.undone)
        } catch {
            show(.failed(Self.undoFailedMessage))
        }
    }

    func changeEntries(
        _ ids: [Entry.ID],
        to change: EntryBatchChange
    ) async {
        let kind: EntryBatch.Kind = switch change {
        case .category: .changedCategory
        case .wallet: .changedWallet
        }

        do {
            let previous = try await dependencies.database.changeEntries(
                ids,
                to: change,
                at: dependencies.clock.now
            )

            let batch = EntryBatch(kind: kind, previous: previous)

            show(.batch(batch))
        } catch {
            show(.failed(Self.changeFailedMessage(of: kind)))
        }
    }

    func deleteEntries(_ ids: [Entry.ID]) async {
        do {
            let items = try await dependencies.database.entryItems(of: ids)
            let refunds = try await dependencies.database.refunds(of: ids)

            let previous = try await dependencies.database.deleteEntries(
                ids,
                at: dependencies.clock.now
            )

            let batch = EntryBatch(
                kind: .deleted,
                previous: previous,
                items: items,
                refunds: refunds
            )

            show(.batch(batch))
        } catch {
            show(.failed(Self.deleteFailedMessage))
        }
    }

    func delete(
        _ id: Entry.ID,
        in list: EntryList?
    ) async {
        let entries = list?.entries ?? []

        guard
            let list,
            let entry = entries.first(where: { $0.id == id })
        else {
            return
        }

        do {
            let items = try await dependencies.database.entryItems(of: id)
            let refunds = try await dependencies.database.refunds(of: [id])

            let deleted = try await dependencies.database.deleteEntry(
                id,
                at: dependencies.clock.now
            )

            let label = EntryChange.label(for: entry) { id in
                list.categories[id]
            } wallet: { id in
                list.wallets[id]
            }

            let fee = deleted.first { $0.transferId == id }

            let change = EntryChange(
                kind: .deleted,
                entry: deleted.first { $0.id == id } ?? entry,
                label: label,
                fee: fee,
                items: items,
                refunds: refunds
            )

            show(change)
        } catch {
            show(.failed(Self.deleteFailedMessage))
        }
    }

    func clearOnTap() {
        guard state.notice?.dismissesOnTap == true else {
            return
        }

        clear()
    }

    func show(_ notice: EntryNoticeModel.Notice) {
        state.notices.entry.show(notice, duration: .seconds(notice.seconds))
    }

    func clear() {
        state.notices.entry.dismiss()
    }
}

private extension EntryNoticeModel {
    static let undoFailedMessage = "取り消せませんでした"
    static let deleteFailedMessage = "削除できませんでした"

    static func changeFailedMessage(of kind: EntryBatch.Kind) -> String {
        switch kind {
        case .changedCategory: "カテゴリを変えられませんでした"
        case .changedWallet: "口座を変えられませんでした"
        case .deleted: deleteFailedMessage
        }
    }

    func undo(_ change: EntryChange) async throws {
        switch change.kind {
        case .recorded:
            try await dependencies.database.deleteEntry(
                change.entry.id,
                restoringNoSpend: change.clearedNoSpendDays,
                at: dependencies.clock.now
            )

        case let .edited(previous, previousFee):
            try await dependencies.database.restoreEntry(
                previous,
                fee: previousFee,
                refunds: change.refunds,
                restoringNoSpend: change.clearedNoSpendDays,
                at: dependencies.clock.now
            )

        case .deleted:
            try await dependencies.database.restoreEntry(
                change.entry,
                fee: change.fee,
                items: change.items,
                refunds: change.refunds,
                at: dependencies.clock.now
            )
        }
    }
}
