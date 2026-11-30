import Core
import Foundation
import Observation
import Store

public extension CategoryEditModel {
    @MainActor
    final class Output {
        let input: Input
        let state: State

        init(
            input: Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension CategoryEditModel.Output {
    var iconColor: String {
        state.submodels.icon.state.fields.color
    }

    var draft: EntryCategoryDraft {
        EntryCategoryDraft(
            kind: input.kind,
            name: state.fields.name,
            mark: state.submodels.icon.mark,
            color: state.submodels.icon.state.fields.color
        )
    }
}

extension CategoryEditModel.Output {
    var snapshot: CategoryEditModel.Snapshot {
        CategoryEditModel.Snapshot(
            draft: draft,
            tags: state.fields.tags.map(\.draft)
        )
    }
}
