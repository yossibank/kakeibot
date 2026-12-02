import Core
import Foundation
import Observation
import Store

public extension CategoryEditModel {
    struct Fields: ScreenEditable {
        public var name = ""

        public internal(set) var tags: [EditingTag] = []
    }

    struct Presented: ScreenEditable {
        public internal(set) var isMovingTag = false
        public internal(set) var ignoresKeyboard = false
        public internal(set) var tagEdit: TagEdit?
        public internal(set) var tagRejection: EntryTagDraft.Problem?
    }

    struct TagEdit: Hashable, Sendable {
        public let target: Target

        public internal(set) var name: String
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    @MainActor
    struct Submodels {
        public let icon = SettingsIconEditorModel(glyph: .food)
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var fields = Fields()
        public var presented = Presented()

        public internal(set) var outcome = ScreenOutcome<Void>()

        public let notices: Notices
        public let submodels = Submodels()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }

    struct EditingTag: Identifiable, Hashable, Sendable {
        public let id: UUID

        public var draft: EntryTagDraft
    }

    struct Snapshot: Equatable {
        let draft: EntryCategoryDraft
        let tags: [EntryTagDraft]
    }
}

public extension CategoryEditModel.TagEdit {
    enum Target: Hashable, Sendable {
        case add
        case rename(UUID)
    }
}

public extension CategoryEditModel.State {
    var tagProblem: String? {
        presented.tagRejection.map(CategoryEditModel.message(for:))
    }
}

extension CategoryEditModel.EditingTag {
    init(_ tag: EntryTag) {
        self.init(
            id: UUID(),
            draft: EntryTagDraft(tag)
        )
    }
}
