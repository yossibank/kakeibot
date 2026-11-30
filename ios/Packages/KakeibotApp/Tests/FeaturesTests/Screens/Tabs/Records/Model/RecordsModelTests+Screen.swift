import Core
import FeatureModels
import Features
import Foundation
import Store
import Testing

extension RecordsModelTests {
    @Test
    func presentsOneThingAtATime() async throws {
        let setup = try await Setup()
        let model = RecordsModel(parts: .system(setup.database), today: setup.today)

        model.present(.markMenu(setup.today))

        #expect(model.state.markMenuDate == setup.today)
        #expect(model.state.sheet == nil)

        model.state.presented.panel.sheet = nil

        #expect(model.state.markMenuDate == setup.today)

        model.present(.stamp(setup.today))

        #expect(model.state.markMenuDate == nil)
        #expect(model.state.sheet == .stamp(setup.today))

        model.closeMarkMenu()

        #expect(model.state.sheet == .stamp(setup.today))

        model.state.presented.panel.sheet = nil

        #expect(model.state.presented.panel.current == nil)
    }

    @Test
    func startsEachSheetFromItsFirstLook() async throws {
        let setup = try await Setup()
        let model = RecordsModel(parts: .system(setup.database), today: setup.today)

        model.present(.filter)
        model.state.fields.filterTab = .tag
        model.state.presented.panel.sheet = nil
        model.present(.filter)

        #expect(model.state.fields.filterTab == .expense)

        model.present(.reward(setup.today))
        model.state.presented.adding.show(.mark)
        model.state.presented.panel.sheet = nil
        model.present(.stamp(setup.today))

        #expect(model.state.presented.adding.current == nil)

        model.state.presented.adding.show(.mark)
        model.finishAddingMark()

        #expect(model.state.presented.adding.current == nil)
    }

    @Test
    func keepsSelectionUntilFinished() async throws {
        let setup = try await Setup()
        let model = RecordsModel(parts: .system(setup.database), today: setup.today)
        let id = Entry.ID()
        let before = model.state.fields.selection

        model.select([])
        let started = model.state.fields.selection

        model.select([id])
        let selected = model.state.fields.selection

        model.finishSelecting()

        #expect(before == nil)
        #expect(started == [])
        #expect(selected == [id])
        #expect(model.state.fields.selection == nil)
    }

    @Test
    func opensAndClosesItemsOfEachEntry() async throws {
        let setup = try await Setup()
        let model = RecordsModel(parts: .system(setup.database), today: setup.today)
        let first = Entry.ID()
        let second = Entry.ID()

        model.toggleItems(of: first)
        model.toggleItems(of: second)
        model.toggleItems(of: first)

        #expect(model.state.presented.openItemIds == [second])
    }

    @Test
    func remembersDirectionOfLastMove() async throws {
        let setup = try await Setup()
        let model = RecordsModel(parts: .system(setup.database), today: setup.today)
        let before = model.state.cursor.isMovingForward

        model.head(forward: false)

        #expect(before)
        #expect(model.state.cursor.isMovingForward == false)
    }
}
