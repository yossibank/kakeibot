import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class CategoryEditModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output
    public let flow: EditFlow<EntryCategory>

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        kind: EntryCategory.Kind,
        editing id: EntryCategory.ID? = nil
    ) {
        let state = State(wait: parts.wait)
        let input = Input(kind: kind, editingId: id)
        let output = Output(input: input, state: state)
        let source = Source(state: state, input: input, output: output, parts: parts)

        self.state = state
        self.input = input
        self.output = output
        self.flow = EditFlow(source: source)
        self.dependencies = parts

        input.baseline = output.snapshot
    }
}

extension CategoryEditModel {
    @MainActor
    struct Source {
        let state: State
        let input: Input
        let output: Output
        let dependencies: ScreenParts

        init(
            state: State,
            input: Input,
            output: Output,
            parts: ScreenParts
        ) {
            self.state = state
            self.input = input
            self.output = output
            self.dependencies = parts
        }
    }
}

public extension CategoryEditModel {
    func setMovingTag(_ isMoving: Bool) {
        state.setMovingTag(isMoving)
    }

    func setIgnoresKeyboard(_ ignores: Bool) {
        state.setIgnoresKeyboard(ignores)
    }

    func addTag(_ name: String) -> Bool {
        state.addTag(name)
    }

    func renameTag(
        _ id: UUID,
        to name: String
    ) -> Bool {
        state.renameTag(id, to: name)
    }

    func moveTag(
        _ id: UUID,
        to index: Int
    ) {
        state.moveTag(id, to: index)
    }

    func removeTag(_ id: UUID) {
        state.removeTag(id)
    }

    func showTag(_ target: CategoryEditModel.TagEdit.Target) {
        state.showTag(target)
    }

    func inputTag(_ name: String) {
        state.inputTag(name)
    }

    func commitTag() -> Bool {
        state.commitTag()
    }

    func closeTag() {
        state.closeTag()
    }

    func start() async {
        await load()
        state.outcome.send(())
    }

    func load() async {
        guard let editingId = input.editingId else {
            return
        }

        do {
            let list = try await dependencies.database.categoryList()
            let entries = try await dependencies.database.entryList().entries
            let category = list.categories.first { $0.id == editingId }

            guard
                let category,
                let icon = list.icons[category.iconId]
            else {
                state.notices.error.show(Self.loadFailedMessage)
                return
            }

            let loaded = EntryCategoryDraft(category, icon: icon)
            let tags = list.tags.filter { $0.categoryId == editingId }

            state.apply(loaded, tags: tags.map(EditingTag.init))
            input.hasEntries = entries.contains { $0.categoryId == editingId }
            input.isHidden = category.archivedAt != nil
            input.baseline = output.snapshot
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    @discardableResult
    func save() async -> EntryCategory? {
        await source.store()
    }
}

extension CategoryEditModel {
    var source: Source {
        Source(state: state, input: input, output: output, parts: dependencies)
    }

    static func message(for problem: EntryTagDraft.Problem) -> String {
        switch problem {
        case .emptyName: "タグの名前を入れてください"
        case .nameTooLong: "タグは \(EntryTagDraft.maxNameLength) 文字までです"
        case .duplicateName: "同じ名前のタグがあります"
        }
    }
}

private extension CategoryEditModel {
    static let loadFailedMessage = "カテゴリを読めませんでした"
    static let inUseMessage = "記録があるので削除できません。非表示にできます"
}

extension CategoryEditModel.Source: EditFlowSource {
    var isEditing: Bool {
        input.editingId != nil
    }

    var isChanged: Bool {
        input.baseline.map { $0 != output.snapshot } ?? false
    }

    var problem: String? {
        output.draft.problems.first?.message
    }

    var isHidden: Bool {
        input.isHidden
    }

    func store() async -> EntryCategory? {
        do {
            return try await dependencies.database.saveCategory(
                output.draft,
                tags: state.fields.tags.map(\.draft),
                editing: input.editingId,
                at: dependencies.clock.now
            )
        } catch {
            state.notices.error.show(SettingsEditMessage.saveFailed, for: error)
            return nil
        }
    }

    func remove() async throws -> Deletion? {
        guard let editingId = input.editingId else {
            return nil
        }

        return try await dependencies.database.deleteCategory(
            editingId,
            at: dependencies.clock.now
        )
    }

    func deleteFailedMessage(for error: any Error) -> String {
        switch error {
        case AppDatabase.CategoryWriteError.hasEntries: CategoryEditModel.inUseMessage
        default: SettingsEditMessage.deleteFailed
        }
    }

    func storeHidden(_ isHidden: Bool) async throws {
        guard let editingId = input.editingId else {
            return
        }

        try await dependencies.database.setHidden(
            editingId,
            isHidden: isHidden,
            at: dependencies.clock.now
        )

        input.isHidden = isHidden
    }
}
