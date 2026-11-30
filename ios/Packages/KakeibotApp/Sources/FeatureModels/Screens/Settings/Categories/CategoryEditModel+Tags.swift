import Core
import Foundation
import Observation
import Store

public extension CategoryEditModel {
    func setMovingTag(_ isMoving: Bool) {
        if state.presented.isMovingTag != isMoving {
            state.presented.isMovingTag = isMoving
        }
    }

    func addTag(_ name: String) -> Bool {
        let draft = EntryTagDraft(name: name)

        guard check(draft, among: state.fields.tags.map(\.draft)) else {
            return false
        }

        let tag = CategoryEditModel.EditingTag(id: UUID(), draft: draft)

        state.fields.tags.append(tag)

        return true
    }

    func renameTag(
        _ id: UUID,
        to name: String
    ) -> Bool {
        guard let index = state.fields.tags.firstIndex(where: { $0.id == id }) else {
            return false
        }

        let others = state.fields.tags.filter { $0.id != id }.map(\.draft)
        var draft = state.fields.tags[index].draft

        draft.name = name

        guard check(draft, among: others) else {
            return false
        }

        state.fields.tags[index].draft = draft

        return true
    }

    func moveTag(
        _ id: UUID,
        to index: Int
    ) {
        guard let from = state.fields.tags.firstIndex(where: { $0.id == id }) else {
            return
        }

        let to = min(max(index, 0), state.fields.tags.count - 1)

        guard from != to else {
            return
        }

        let tag = state.fields.tags.remove(at: from)

        state.fields.tags.insert(tag, at: to)
    }

    func removeTag(_ id: UUID) {
        state.fields.tags.removeAll { $0.id == id }
    }

    func showTag(_ target: CategoryEditModel.TagEdit.Target) {
        let name = switch target {
        case .add: ""
        case let .rename(id): state.fields.tags.first { $0.id == id }?.draft.name ?? ""
        }

        state.presented.tagRejection = nil
        state.presented.tagEdit = CategoryEditModel.TagEdit(target: target, name: name)
    }

    func inputTag(_ name: String) {
        if let tagEdit = state.presented.tagEdit,
           tagEdit.name != name {
            state.presented.tagEdit?.name = name
        }
    }

    func commitTag() -> Bool {
        guard let tagEdit = state.presented.tagEdit else {
            return true
        }

        return switch tagEdit.target {
        case .add: addTag(tagEdit.name)
        case let .rename(id): renameTag(id, to: tagEdit.name)
        }
    }

    func closeTag() {
        if state.presented.tagRejection != nil {
            state.presented.tagRejection = nil
        }

        if state.presented.tagEdit != nil {
            state.presented.tagEdit = nil
        }
    }
}
