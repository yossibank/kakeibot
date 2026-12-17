import Core
import FeatureModels
import Foundation
import Store
import Testing

extension RecordsModelTests {
    @Test
    func marksRecordedEntriesFresh() async throws {
        let setup = try await Setup()
        try await setup.save(.expense, amount: 980, on: "2026-10-12")
        try await setup.save(.expense, amount: 220, on: "2026-10-12")
        let model = RecordsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let entries = try #require(model.output.days.first?.entries)
        let entry = try #require(entries.first)
        let fee = try #require(entries.last)

        model.markFresh(EntryChange(kind: .recorded, entry: entry, label: "", fee: fee))

        #expect(model.state.presented.freshIds == [entry.id, fee.id])
    }

    @Test
    func skipsEditedAndDeletedEntries() async throws {
        let setup = try await Setup()
        try await setup.save(.expense, amount: 980, on: "2026-10-12")
        let model = RecordsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let entry = try #require(model.output.days.first?.entries.first)

        model.markFresh(EntryChange(
            kind: .edited(previous: entry, previousFee: nil),
            entry: entry,
            label: ""
        ))
        model.markFresh(EntryChange(kind: .deleted, entry: entry, label: ""))

        #expect(model.state.presented.freshIds.isEmpty)
    }

    @Test
    func clearsFreshEntries() async throws {
        let setup = try await Setup()
        try await setup.save(.expense, amount: 980, on: "2026-10-12")
        let model = RecordsModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let entry = try #require(model.output.days.first?.entries.first)
        model.markFresh(EntryChange(kind: .recorded, entry: entry, label: ""))

        model.clearFresh()

        #expect(model.state.presented.freshIds.isEmpty)
    }
}
