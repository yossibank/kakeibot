import Core
import FeatureModels
import Features
import Foundation
import Store
import Testing

@MainActor
struct HomeSectionListModelTests {
    @Test
    func loadsStandardLayout() async throws {
        let database = try AppDatabase.inMemory()
        let model = Self.model(database)

        await model.load()

        #expect(model.input.saved == .loaded(.standard))
        #expect(model.state.fields.layout == .standard)
    }

    @Test
    func savesMovedSection() async throws {
        let database = try AppDatabase.inMemory()
        let model = Self.model(database)
        await model.load()

        model.move(.recent, toSlot: 0)
        await model.save()
        let order = try await database.setting(.homeSections)
        let reloaded = Self.model(database)
        await reloaded.load()

        #expect(order.first == .recent)
        #expect(reloaded.state.fields.layout == model.state.fields.layout)
    }

    @Test
    func tellsWhenLayoutCannotBeSaved() async throws {
        let database = try AppDatabase.inMemory()
        let model = Self.model(database)
        await model.load()
        model.move(.recent, toSlot: 0)
        try await database.failWrites(to: "setting")

        await model.save()
        let order = try await database.setting(.homeSections)

        #expect(model.state.notices.error.message == "設定を保存できませんでした")
        #expect(order == HomeSection.standard)
    }
}

extension HomeSectionListModelTests {
    @Test
    func movesDraggedSectionFromWhereItStarted() async throws {
        let database = try AppDatabase.inMemory()
        let model = Self.model(database)
        await model.load()
        let moved = try #require(model.state.fields.layout.slots.compactMap(\.section).last)
        let other = try #require(model.state.fields.layout.slots.compactMap(\.section).first)
        let start = try #require(model.state.fields.layout.slots.firstIndex(of: .section(moved)))

        model.startDragging(moved)
        model.startDragging(other)
        let dragging = model.state.presented.dragging

        model.moveDragging(bySlots: -start)
        let isFinished = model.finishDragging()
        let isFinishedAgain = model.finishDragging()

        #expect(dragging?.section == moved)
        #expect(dragging?.start == start)
        #expect(model.state.fields.layout.slots.first == .section(moved))
        #expect(isFinished)
        #expect(!isFinishedAgain)
        #expect(model.state.presented.dragging == nil)
    }

    @Test
    func hidesAndShowsSectionButKeepsTheLastOne() async throws {
        let database = try AppDatabase.inMemory()
        let model = Self.model(database)
        await model.load()
        let visible = model.state.fields.layout.visible

        for section in visible {
            model.setHidden(section, true)
        }

        let remaining = model.state.fields.layout.visible

        model.setHidden(.bills, false)

        #expect(remaining == [visible.last].compactMap(\.self))
        #expect(model.state.fields.layout.visible.contains(.bills))
    }
}

private extension HomeSectionListModelTests {
    static func model(_ database: AppDatabase) -> HomeSectionListModel {
        HomeSectionListModel(
            parts: .system(database),
            today: LocalDate(Date(), in: .current),
            newsVersion: "1.0.0"
        )
    }
}
