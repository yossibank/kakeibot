import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension CategoryEditSheet {
    var tagName: Binding<String> {
        Binding {
            model.state.presented.tagEdit?.name ?? ""
        } set: { name in
            model.inputTag(name)
        }
    }

    var tagItems: [TagLine<UUID>.Item] {
        model.state.fields.tags.map { TagLine.Item(id: $0.id, name: $0.draft.name) }
    }

    var tags: some View {
        SettingsFormSection("タグ") {
            TagLine(tagItems, selection: nil) { id in
                editTag(id)
            } onAdd: {
                addTag()
            } onMove: { id, index in
                model.moveTag(id, to: index)
            }
            .onPreferenceChange(TagLineMovingKey.self) { isMoving in
                model.setMovingTag(isMoving)
            }

            if model.state.fields.tags.count > 1 {
                SettingsNote("長押しで並べ替えられます")
            }
        }
    }

    func tagCard(_ edit: TagEdit) -> some View {
        CategoryTagCard(
            name: tagName,
            isFocused: $isTagFocused,
            isAdding: edit.target == .add,
            errorMessage: model.state.tagProblem,
            onCommit: {
                commitTag()
            },
            onDelete: deleteAction(for: edit),
            onClose: {
                cancelTag()
            }
        )
    }

    func deleteAction(for edit: TagEdit) -> (() -> Void)? {
        guard case let .rename(id) = edit.target else {
            return nil
        }

        return {
            model.removeTag(id)
            closeTag()
        }
    }

    func addTag() {
        showTag(.add)
    }

    func editTag(_ id: UUID) {
        showTag(.rename(id))
    }

    func closeTag() {
        isTagFocused = nil

        withAnimation(.snappy(duration: 0.2)) {
            model.closeTag()
        }
    }

    func commitTag() {
        guard model.commitTag() else {
            return
        }

        closeTag()

        if startsAddingTag {
            save()
        }
    }

    func cancelTag() {
        closeTag()

        if startsAddingTag {
            model.flow.discard()
        }
    }

    func showTag(_ target: TagEdit.Target) {
        focus = nil
        model.setIgnoresKeyboard(true)

        withAnimation(.snappy(duration: 0.25)) {
            model.showTag(target)
        }
    }
}
