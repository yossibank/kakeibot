import Core
import FeatureModels
import Foundation
import Store
import Testing

extension BudgetListModelTests {
    @Test
    func countsOnlyOwnShareOfRefundedEntry() async throws {
        let setup = try await HomeModelTests.Setup()
        try await setup.save(.expense, amount: 20000, daysAgo: 0)
        let entry = try #require(try setup.database.snapshot().entries.first)
        var draft = EntryDraft(entry)
        draft.refundAmount = 15000
        try await setup.database.saveEntry(draft, editing: entry.id, at: Date())
        let model = BudgetListModel(parts: .system(setup.database), today: setup.today)

        await model.load()

        #expect(model.output.spent(for: nil) == 5000)
    }
}
