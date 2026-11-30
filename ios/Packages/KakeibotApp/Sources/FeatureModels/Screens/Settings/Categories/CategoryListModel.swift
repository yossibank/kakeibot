import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class CategoryListModel {
    public let state: State
    public let input: SettingsBoardSnapshotInput<CategoryList>
    public let output: Output
    public let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        kind: EntryCategory.Kind = .expense
    ) {
        let state = State(kind: kind, wait: parts.wait)
        let input = SettingsBoardSnapshotInput<CategoryList>(screen: .categories)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = parts
    }
}

extension CategoryListModel: SettingsBoardListModel {
    public typealias Item = EntryCategory

    public static let loadFailedMessage = "カテゴリを読めませんでした"

    public func read() async throws -> CategoryList {
        try await dependencies.database.categoryList()
    }

    public func updates() -> some AsyncSequence<CategoryList, any Error> {
        dependencies.database.categoryListUpdates()
    }
}

extension CategoryListModel: SettingsBoardModel {
    public func remove(_ id: EntryCategory.ID) async throws -> Deletion {
        try await dependencies.database.deleteCategory(
            id,
            at: dependencies.clock.now
        )
    }

    public func isInUse(_ error: any Error) -> Bool {
        error as? AppDatabase.CategoryWriteError == .hasEntries
    }
}
