import Core
import Foundation
import Observation
import Store

public extension CategoryListModel {
    @MainActor
    final class Output: SettingsBoardOutput {
        public let state: State

        let input: SettingsBoardSnapshotInput<CategoryList>

        init(
            input: SettingsBoardSnapshotInput<CategoryList>,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension CategoryListModel.Output {
    var items: [EntryCategory] {
        let categories = input.snapshot?.categories ?? []
        return categories.filter { $0.kind == state.fields.kind }
    }

    func icon(for category: EntryCategory) -> Icon? {
        input.snapshot?.icons[category.iconId]
    }
}
