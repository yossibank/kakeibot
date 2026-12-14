import Core
import FeatureModels
import Features
import Foundation
import Store
import Testing

extension EntryModelTests {
    @Test
    func takesTodayFromClock() async throws {
        let setup = try await Setup()
        let model = await Self.fixedModel(setup)
        let today = LocalDate(Self.fixedNow, in: .current)
        #expect(model.input.today == today)
    }

    @Test
    func followsTodayWhenDayChanges() async throws {
        let setup = try await Setup()
        let model = await Self.fixedModel(setup)
        let today = LocalDate(Self.fixedNow, in: .current)
        let later = today.adding(days: 1)

        model.setToday(later)

        #expect(model.input.today == later)
        #expect(model.state.payment.date == today)
    }
}

private extension EntryModelTests {
    static let fixedNow = Date(timeIntervalSince1970: 1_791_774_000)

    static func fixedModel(_ setup: Setup) async -> EntryModel {
        let today = LocalDate(fixedNow, in: .current)

        let model = EntryModel(
            parts: ScreenParts(database: setup.database, clock: .fixed(fixedNow)),
            date: today
        )

        await model.load()

        return model
    }
}
