import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class SettingsMenuResetModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: ScreenParts

    public init(parts: ScreenParts) {
        let input = Input()

        self.state = State(wait: parts.wait)
        self.input = input
        self.output = Output(input: input)
        self.dependencies = parts
    }
}

public extension SettingsMenuResetModel {
    @discardableResult
    func prepare() async -> Bool {
        guard !state.task.isRunning else {
            return false
        }

        do {
            try await state.task.attempt {
                input.count = try await dependencies.database.deletableRecordCount()
                input.hasSharedWallets = try await sharesWallets()
            }
        } catch {
            state.notices.error.show(Self.loadFailedMessage, for: error)
            state.presented.prompt.close(.deleteAll)
            return false
        }

        guard input.count > 0 else {
            state.notices.error.inform(Self.emptyMessage)
            state.presented.prompt.close(.deleteAll)
            return false
        }

        state.presented.prompt.show(.deleteAll)

        return true
    }

    func deleteAll() async {
        guard !state.task.isRunning else {
            return
        }

        do {
            try await state.task.attempt {
                try await dependencies.database.deleteAllRecords(at: dependencies.clock.now)
            }

            state.notices.error.inform(Self.deletedMessage)
        } catch {
            state.notices.error.show(Self.deleteFailedMessage, for: error)
        }
    }
}

private extension SettingsMenuResetModel {
    static let emptyMessage = "削除する記録はありません"
    static let deletedMessage = "記録をすべて削除しました"
    static let loadFailedMessage = "記録の件数を読めませんでした"
    static let deleteFailedMessage = "記録を削除できませんでした"

    func sharesWallets() async throws -> Bool {
        for try await shares in dependencies.database.walletShareUpdates() {
            if shares.contains(where: \.isShared) {
                return true
            }

            break
        }

        for try await joined in dependencies.database.joinedShareUpdates() {
            return !joined.isEmpty
        }

        return false
    }
}
