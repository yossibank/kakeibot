import Core
import Foundation
import Observation
import Store

public extension BackupModel {
    struct Previous: Equatable, Sendable {
        public let url: URL
        public let date: Date
    }
}

public extension BackupModel {
    func loadPrevious() async {
        let stash = dependencies.stash

        input.previous = await Task.detached {
            Self.previous(in: stash)
        }.value
    }

    @discardableResult
    func read(_ result: Result<URL, any Error>) async -> Bool {
        state.notices.done = nil

        guard case let .success(url) = result else {
            state.notices.error.show(Self.readFailedMessage)
            state.presented.dialog.close(.restore)
            return false
        }

        let export = await Task.detached {
            Result {
                let isAccessing = url.startAccessingSecurityScopedResource()

                defer {
                    if isAccessing {
                        url.stopAccessingSecurityScopedResource()
                    }
                }

                return try ExportV1(json: Data(contentsOf: url))
            }
        }.value

        return accept(export)
    }

    @discardableResult
    func read(_ data: Data) -> Bool {
        accept(Result { try ExportV1(json: data) })
    }

    @discardableResult
    func readPrevious(_ item: Previous) async -> Bool {
        state.notices.done = nil

        let export = await Task.detached {
            Result {
                try ExportV1(json: Data(contentsOf: item.url))
            }
        }.value

        return accept(export)
    }

    func cancelRestore() {
        state.presented.pending = nil
    }

    func restore() async {
        guard
            let pending = state.presented.pending,
            !state.task.isRunning
        else {
            return
        }

        guard await !isSyncActiveNow() else {
            state.presented.pending = nil
            state.notices.error.show(Self.syncActiveMessage)
            return
        }

        defer {
            state.finishWorking()
        }

        do {
            let app = ExportV1.App(platform: .ios, version: dependencies.appVersion)
            let stash = dependencies.stash

            try await state.task.attempt {
                try await dependencies.database.restoreBackup(
                    pending,
                    stashingAt: dependencies.clock.now,
                    app: app
                ) {
                    try stash.save($0)
                }
            }

            try? await dependencies.database.setSetting(.backupExportedAt, to: pending.exportedAt)
            state.notices.done = .restored

            if pending.data.needsNotifications {
                await dependencies.permission.requestIfUndecided()
            }
        } catch {
            state.notices.error.show(Self.restoreFailedMessage, for: error)
        }

        await loadPrevious()
        state.presented.pending = nil
    }
}

private extension BackupModel {
    static func readMessage(for error: any Error) -> String {
        switch error as? ExportV1.ReadError {
        case .unknownFormat: unknownFormatMessage
        case .unsupportedVersion: newerVersionMessage
        case .missingTransfer: missingTransferMessage
        case nil: readFailedMessage
        }
    }

    func accept(_ export: Result<ExportV1, any Error>) -> Bool {
        do {
            state.presented.pending = try export.get()
            state.presented.dialog.show(.restore)
            return true
        } catch {
            state.notices.error.show(Self.readMessage(for: error))
            state.presented.dialog.close(.restore)
            return false
        }
    }

    func isSyncActiveNow() async -> Bool {
        do {
            for try await activity in dependencies.database.syncActivityUpdates() {
                return activity.isActive
            }
        } catch {
            return true
        }

        return true
    }
}

extension BackupModel.Previous: Identifiable {
    public var id: URL {
        url
    }
}
