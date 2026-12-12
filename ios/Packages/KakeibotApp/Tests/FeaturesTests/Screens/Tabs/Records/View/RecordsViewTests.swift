import Core
@testable import FeatureModels
@testable import Features
import Store
import SwiftUI
import Testing

@MainActor
struct RecordsViewTests {
    static let limit = 30

    @Test
    func dayCardTypesStayShallow() throws {
        let database = try AppDatabase.inMemory()
        let today = LocalDate(Date(), in: .current)
        let model = RecordsModel(parts: .system(database), today: today)

        let view = RecordsView(
            model: model,
            onOpenEntry: { _ in },
            onAddEntry: { _ in },
            onOpenRecurring: { _ in },
            onChangeEntries: { _, _ in },
            onDeleteEntries: { _ in }
        )

        let depths = [
            "dayHeader": TypeDepth.measure(view.dayHeader(today, day: nil).body),
            "shownDayCard": TypeDepth.measure(view.shownDayCard)
        ]

        for (name, depth) in depths.sorted(by: { $0.key < $1.key }) {
            #expect(depth <= Self.limit, "\(name): \(depth)")
        }
    }
}
