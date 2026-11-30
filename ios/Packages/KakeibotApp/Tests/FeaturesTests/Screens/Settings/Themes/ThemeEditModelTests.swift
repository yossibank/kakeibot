import Core
@testable import FeatureModels
@testable import Features
import Store
import Testing

@MainActor
struct ThemeEditModelTests {
    @Test
    func choosesNewTheme() async throws {
        let setup = try await HomeModelTests.Setup()

        let model = ThemeEditModel(
            parts: .system(setup.database),
            editing: nil,
            base: ThemePreset.forest.palette
        )

        model.rename("森の夜")

        let isSaved = await model.save() != nil
        let themes = try await setup.database.customThemes()
        let choice = try await setup.database.setting(.theme)

        #expect(isSaved)
        #expect(themes.map(\.name) == ["森の夜"])
        #expect(choice == themes.first.map { .custom($0.id) })
    }

    @Test
    func restoresDeletedChosenTheme() async throws {
        let setup = try await HomeModelTests.Setup()

        let creating = ThemeEditModel(
            parts: .system(setup.database),
            editing: nil,
            base: ThemePreset.forest.palette
        )

        creating.rename("森の夜")
        _ = await creating.save()
        let theme = try #require(try await setup.database.customThemes().first)

        let editing = ThemeEditModel(
            parts: .system(setup.database),
            editing: theme,
            base: ThemePreset.forest.palette
        )

        await editing.flow.delete().value
        let deletion = try #require(editing.flow.state.outcome.value?.deletion)
        let afterDelete = try await setup.database.setting(.theme)

        let switcher = AppIconListModelTests.Switcher(name: nil)
        let appIcon = AppIconListModel(switcher: switcher.client)
        let list = ThemeListModel(parts: .system(setup.database), appIcon: appIcon)
        await list.restore(deletion)

        #expect(afterDelete == .preset(.white))
        #expect(list.input.current == .custom(theme.id))
        #expect(list.input.customThemes == [theme])
    }

    @Test
    func keepsTextReadableWhenBackgroundChanges() async throws {
        let setup = try await HomeModelTests.Setup()
        let model = ThemeEditModel(
            parts: .system(setup.database),
            editing: nil,
            base: .night
        )

        model.choose("#FFFFFF", for: .background)

        #expect(model.state.fields.draft.background == "#FFFFFF")
        #expect(model.output.palette.unreadableRoles.isEmpty)
    }

    @Test
    func disablesUnreadableSwatches() async throws {
        let setup = try await HomeModelTests.Setup()
        let model = ThemeEditModel(
            parts: .system(setup.database),
            editing: nil,
            base: .night
        )

        let dark = model.output.isAvailable("#1E1E22", for: .text)
        let light = model.output.isAvailable("#EDE6D6", for: .text)

        #expect(!dark)
        #expect(light)
    }

    @Test
    func blocksUnreadableColors() async throws {
        let setup = try await HomeModelTests.Setup()
        let model = ThemeEditModel(
            parts: .system(setup.database),
            editing: nil,
            base: .night
        )

        model.state.fields.draft.name = "読めない"
        model.state.fields.draft.text = model.state.fields.draft.background

        #expect(!model.flow.output.canSave)
        #expect(model.flow.output.saveTitle == "文字が読みにくい色です")
    }
}
