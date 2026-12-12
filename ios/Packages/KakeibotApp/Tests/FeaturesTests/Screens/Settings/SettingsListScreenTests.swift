import Core
@testable import Features
import Store
import SwiftUI
import Testing

@MainActor
struct SettingsListScreenTests {
    static let limit = 28

    @Test
    func listScreenTypesStayShallow() throws {
        let database = try AppDatabase.inMemory()
        let now = Date()
        let today = LocalDate(now, in: .current)

        try database.insertDefaultsIfEmpty(at: now)

        let depths = [
            "CategoryListView": TypeDepth.measure(CategoryListView(parts: .system(database)).body),
            "StampListView": TypeDepth.measure(StampListView(parts: .system(database)).body),
            "RewardRuleListView": TypeDepth
                .measure(RewardRuleListView(parts: .system(database)).body),
            "WalletListView": TypeDepth.measure(WalletListView(parts: .system(database)).body),
            "RecurringListView": TypeDepth.measure(RecurringListView(
                board: RecurringBoard(parts: .system(database), today: today)
            ).body),
            "TemplateListView": TypeDepth.measure(TemplateListView(parts: .system(database)).body)
        ]

        for (name, depth) in depths.sorted(by: { $0.key < $1.key }) {
            #expect(depth <= Self.limit, "\(name): \(depth)")
        }
    }
}
