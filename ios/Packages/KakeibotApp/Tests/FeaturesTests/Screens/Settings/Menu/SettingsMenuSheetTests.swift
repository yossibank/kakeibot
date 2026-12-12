import Core
@testable import FeatureModels
@testable import Features
import Store
import SwiftUI
import Testing

@MainActor
struct SettingsMenuSheetTests {
    static let limit = 14

    @Test
    func sectionTypesStayShallow() throws {
        let database = try AppDatabase.inMemory()
        let now = Date()

        try database.insertDefaultsIfEmpty(at: now)

        let sheet = SettingsMenuSheet(
            parts: .system(database),
            today: LocalDate(now, in: .current),
            appIcon: AppIconListModel()
        )

        let depths = [
            "recordSection": TypeDepth.measure(sheet.recordSection),
            "budgetSection": TypeDepth.measure(sheet.budgetSection),
            "funSection": TypeDepth.measure(sheet.funSection),
            "homeSection": TypeDepth.measure(sheet.homeSection),
            "lookSection": TypeDepth.measure(sheet.lookSection),
            "dataSection": TypeDepth.measure(sheet.dataSection),
            "aboutSection": TypeDepth.measure(sheet.aboutSection)
        ]

        for (name, depth) in depths.sorted(by: { $0.key < $1.key }) {
            #expect(depth <= Self.limit, "\(name): \(depth)")
        }
    }
}
