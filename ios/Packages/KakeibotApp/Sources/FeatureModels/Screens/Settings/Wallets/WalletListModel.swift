import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class WalletListModel {
    public let state: SettingsBoardMovingState<Wallet.ID>
    public let input: SettingsBoardSnapshotInput<EntryList>
    public let output: Output
    public let dependencies: ScreenParts

    public init(parts: ScreenParts) {
        let state = SettingsBoardMovingState<Wallet.ID>(wait: parts.wait)
        let input = SettingsBoardSnapshotInput<EntryList>(screen: .wallets)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = parts
    }
}

public extension WalletListModel {
    func balance(of wallet: Wallet) -> Int {
        output.balance(of: wallet, through: dependencies.clock.today)
    }
}

extension WalletListModel: SettingsBoardDatabaseModel {
    public typealias Item = Wallet

    public static let loadFailedMessage = "口座を読めませんでした"

    public func read() async throws -> EntryList {
        try await dependencies.database.entryList()
    }

    public func updates() -> some AsyncSequence<EntryList, any Error> {
        dependencies.database.entryListUpdates()
    }
}

extension WalletListModel: SettingsBoardModel {
    public func remove(_ id: Wallet.ID) async throws -> Deletion {
        try await dependencies.database.deleteWallet(id, at: dependencies.clock.now)
    }

    public func hideFailedMessage(for error: any Error) -> String? {
        guard error as? AppDatabase.WalletWriteError == .lastShownWallet else {
            return nil
        }

        return AppDatabase.WalletWriteError.lastShownMessage
    }

    public func deleteFailedMessage(for error: any Error) -> String? {
        AppDatabase.WalletWriteError.deleteMessage(for: error)
    }

    public func isInUse(_ error: any Error) -> Bool {
        error as? AppDatabase.WalletWriteError == .hasEntries
    }
}
