import Core
import Foundation
import Observation
import Store

public extension StampListModel {
    @MainActor
    final class Output: SettingsBoardOutput {
        public let state: SettingsBoardMovingState<ShelfIcon.ID>

        let input: SettingsBoardSnapshotInput<ShelfIconList>

        init(
            input: SettingsBoardSnapshotInput<ShelfIconList>,
            state: SettingsBoardMovingState<ShelfIcon.ID>
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension StampListModel.Output {
    var items: [ShelfIcon] {
        input.snapshot?.shelfIcons ?? []
    }

    func icon(for shelfIcon: ShelfIcon) -> Icon? {
        input.snapshot?.icons[shelfIcon.iconId]
    }
}
