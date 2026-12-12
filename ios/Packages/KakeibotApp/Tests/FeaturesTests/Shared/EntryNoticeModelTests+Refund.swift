import Core
import FeatureModels
import Foundation
import Store
import Testing

extension EntryNoticeModelTests {
    @Test(arguments: [false, true])
    func restoresReceivedRefund(asBatch: Bool) async throws {
        let setup = try await Setup()
        let saved = try await setup.saveEntry()
        var draft = EntryDraft(saved)
        draft.refundAmount = 500
        try await setup.database.saveEntry(draft, editing: saved.id, at: Date())

        try await setup.database.receiveRefund(
            of: saved.id,
            to: saved.walletId,
            on: setup.date,
            at: Date()
        )

        if asBatch {
            await setup.notice.deleteEntries([saved.id])
        } else {
            let list = try await setup.database.entryList()
            await setup.notice.delete(saved.id, in: list)
        }

        let deleted = try await setup.database.refunds(of: [saved.id])
        await setup.notice.undo()
        let restored = try await setup.database.refunds(of: [saved.id])

        #expect(deleted.isEmpty)
        #expect(restored.map(\.amount) == [500])
    }
}
