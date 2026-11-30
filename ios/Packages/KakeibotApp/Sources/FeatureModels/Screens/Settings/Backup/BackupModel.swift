import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class BackupModel {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: Dependencies

    public init(
        parts: ScreenParts,
        stash: BackupStash = .standard,
        appVersion: String = Bundle.main.shortVersion,
        permission: NotificationPermission = .allowed
    ) {
        let state = State(wait: parts.wait)
        let input = Input()

        self.state = state
        self.input = input
        self.output = Output(state: state)

        self.dependencies = Dependencies(
            database: parts.database,
            clock: parts.clock,
            stash: stash,
            appVersion: appVersion,
            permission: permission
        )
    }
}

extension BackupModel {
    struct Dependencies {
        let database: AppDatabase
        let clock: ScreenClock
        let stash: BackupStash
        let appVersion: String
        let permission: NotificationPermission
    }
}

public extension BackupModel {
    static func exportAgeText(
        exportedAt: Date?,
        firstCreatedAt: Date? = nil,
        now: Date,
        calendar: Calendar = .current
    ) -> String? {
        guard let since = exportedAt ?? firstCreatedAt else {
            return nil
        }

        let months = calendar.dateComponents([.month], from: since, to: now).month ?? 0

        guard months >= 1 else {
            return nil
        }

        guard exportedAt != nil else {
            return "未"
        }

        return months < 12 ? "\(months) か月前" : "\(months / 12) 年前"
    }

    func observeSync() async {
        do {
            for try await activity in dependencies.database.syncActivityUpdates() {
                input.isSyncActive = activity.isActive
            }
        } catch {
            input.isSyncActive = false
        }
    }

    @discardableResult
    func makeFile(_ kind: FileKind) async -> Bool {
        guard !state.task.isRunning else {
            return false
        }

        let date = dependencies.clock.now

        state.notices.done = nil

        defer {
            finishWorking()
        }

        do {
            let data = try await state.task.attempt {
                try await self.data(of: kind, at: date)
            }

            let name = Self.fileName(of: kind, at: date)

            state.presented.file = BackupFile(kind: kind, data: data, name: name)
            state.presented.dialog.show(.exporter)

            return true
        } catch {
            state.notices.error.show(Self.exportFailedMessage)
            state.presented.dialog.close(.exporter)
            return false
        }
    }

    func finishExport(_ result: Result<URL, any Error>) async {
        let kind = state.presented.file?.kind

        state.presented.file = nil

        switch result {
        case .success:
            state.notices.done = .exported

            if kind == .json {
                try? await dependencies.database.setSetting(
                    .backupExportedAt,
                    to: dependencies.clock.now
                )
            }

        case .failure:
            state.notices.error.show(Self.exportFailedMessage)
        }
    }

    func press(_ row: BackupModel.Row) {
        if state.presented.pressed != row {
            state.presented.pressed = row
        }
    }
}

extension BackupModel {
    static let readFailedMessage = "ファイルを読めませんでした"
    static let syncActiveMessage = "同期と共有をやめると、読み込めます"
    static let restoreFailedMessage = "バックアップを読めませんでした。いまのデータはそのままです"
    static let unknownFormatMessage = "かけいぼっとのバックアップではありません"
    static let newerVersionMessage = "新しい版のアプリで書き出したファイルです"
    static let missingTransferMessage = "元の振替が無い手数料があるため、読み込めません"

    static func fileName(
        of kind: FileKind,
        at date: Date
    ) -> String {
        let day = text(
            of: date,
            format: "\(year: .defaultDigits)-\(month: .twoDigits)-\(day: .twoDigits)"
        )

        return "kakeibot-\(day).\(kind.rawValue)"
    }

    static func dayText(_ date: Date) -> String {
        text(
            of: date,
            format: "\(year: .defaultDigits)/\(month: .defaultDigits)/\(day: .defaultDigits)"
        )
    }

    static func dayTimeText(_ date: Date) -> String {
        let hour = Date.FormatStyle.Symbol.VerbatimHour.defaultDigits(
            clock: .twentyFourHour,
            hourCycle: .zeroBased
        )

        let time = text(of: date, format: "\(hour: hour):\(minute: .twoDigits)")

        return "\(dayText(date)) \(time)"
    }

    static func text(
        of date: Date,
        format: Date.FormatString
    ) -> String {
        let style = Date.VerbatimFormatStyle(
            format: format,
            timeZone: .current,
            calendar: Calendar(identifier: .gregorian)
        )

        return date.formatted(style)
    }

    nonisolated static func previous(in stash: BackupStash) -> [Previous] {
        stash.load().compactMap { item in
            (try? ExportV1(json: item.data)).map {
                Previous(url: item.url, date: $0.exportedAt)
            }
        }
    }

    func finishWorking() {
        if state.presented.pressed != nil {
            state.presented.pressed = nil
        }
    }
}

private extension BackupModel {
    static let exportFailedMessage = "書き出せませんでした"

    func data(
        of kind: FileKind,
        at date: Date
    ) async throws -> Data {
        switch kind {
        case .json:
            let app = ExportV1.App(platform: .ios, version: dependencies.appVersion)
            return try await dependencies.database.backup(at: date, app: app)

        case .csv:
            return try await dependencies.database.spreadsheet()
        }
    }
}

extension BackupModel: SettingsFoldModel {
    public func foldStore() -> SettingsFoldStore {
        SettingsFoldStore(dependencies.database)
    }
}

extension ExportV1.Tables {
    var needsNotifications: Bool {
        let hasReminder = settings.contains { $0.key == .reminderTime }
        let hasNotice = recurrings.contains { $0.archivedAt == nil && $0.remindDaysBefore != nil }
        return hasReminder || hasNotice
    }
}
