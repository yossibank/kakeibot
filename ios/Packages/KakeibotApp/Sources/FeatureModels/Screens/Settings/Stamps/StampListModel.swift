import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class StampListModel {
    public let state: SettingsBoardMovingState<ShelfIcon.ID>
    public let input: SettingsBoardSnapshotInput<ShelfIconList>
    public let output: Output
    public let dependencies: ScreenParts

    public init(parts: ScreenParts) {
        let state = SettingsBoardMovingState<ShelfIcon.ID>(wait: parts.wait)
        let input = SettingsBoardSnapshotInput<ShelfIconList>(screen: .stamps)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = parts
    }
}

extension StampListModel: SettingsBoardDatabaseModel {
    public typealias Item = ShelfIcon

    public static let loadFailedMessage = "スタンプを読めませんでした"

    public func read() async throws -> ShelfIconList {
        try await dependencies.database.shelfIconList()
    }

    public func updates() -> some AsyncSequence<ShelfIconList, any Error> {
        dependencies.database.shelfIconListUpdates()
    }
}

extension StampListModel: SettingsBoardModel {
    public func remove(_ id: ShelfIcon.ID) async throws -> Deletion {
        try await dependencies.database.deleteShelfIcon(id)
    }
}
