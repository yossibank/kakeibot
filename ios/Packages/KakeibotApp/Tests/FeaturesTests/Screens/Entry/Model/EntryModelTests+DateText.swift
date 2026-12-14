import Core
import FeatureModels
import Features
import Testing

extension EntryModelTests {
    @Test(arguments: try dateTextCases)
    func describesDate(fixture: DateTextCase) {
        let description = EntryModel.dateText(for: fixture.date, today: fixture.today)
        #expect(description == fixture.text)
    }

    @Test(arguments: try dateTextCases)
    func shortensDate(fixture: DateTextCase) {
        let description = EntryModel.shortDateText(for: fixture.date, today: fixture.today)
        #expect(description == fixture.short)
    }
}

extension EntryModelTests {
    struct DateTextCase: Decodable, Sendable {
        let summary: String
        let today: LocalDate
        let date: LocalDate
        let text: String
        let short: String
    }

    nonisolated static var dateTextCases: [DateTextCase] {
        get throws {
            try FeaturesFixture.cases("entry/entry-date-text.json")
        }
    }
}
