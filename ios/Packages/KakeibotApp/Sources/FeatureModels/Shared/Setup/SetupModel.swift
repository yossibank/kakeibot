import Core
import Observation
import Store

@MainActor
@Observable
public final class SetupModel: ScreenModel {
    public let state: ErrorNoticeState
    public let input: Input
    public let output: Output

    let dependencies: Dependencies

    public init(
        parts: ScreenParts,
        newsVersion: String
    ) {
        let input = Input(newsVersion: newsVersion)

        self.state = ErrorNoticeState(wait: parts.wait)
        self.input = input
        self.output = Output(input: input)
        self.dependencies = Dependencies(database: parts.database)
    }
}

extension SetupModel {
    struct Dependencies {
        let database: AppDatabase
    }
}

public extension SetupModel {
    static let loadFailedMessage = "設定を読めませんでした"

    func run() async {
        let database = dependencies.database

        await observeAll([
            {
                await self.observe(database.setupProgressUpdates(), into: \.input.progress)
            },
            {
                await self.observe(
                    database.settingUpdates(.setupCardClosed),
                    into: \.input.cardClosed
                )
            },
            {
                await self.observe(
                    database.settingUpdates(.entryOpened),
                    into: \.input.isEntryOpened
                )
            },
            {
                await self.observe(
                    database.settingUpdates(.launchScreen),
                    into: \.input.launchScreen
                )
            },
            {
                await self.observe(database.settingUpdates(.theme), into: \.input.theme)
            },
            {
                await self.observe(database.customThemeUpdates(), into: \.input.customThemes)
            },
            {
                await self.observeSeenNews()
            }
        ])
    }

    func markNewsSeen() async {
        let version = input.newsVersion

        guard AppVersion.isNewer(version, than: output.seenNewsVersion) else {
            return
        }

        input.seenNews = .loaded(version)

        do {
            try await dependencies.database.setSetting(.whatsNewSeenVersion, to: version)
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
        }
    }

    func markEntryOpened() async {
        guard !input.isEntryOpened else {
            return
        }

        input.isEntryOpened = true
        await save(.entryOpened, to: true)
    }

    func closeCard() async {
        input.cardClosed = true
        await save(.setupCardClosed, to: true)
    }
}

private extension SetupModel {
    static let saveFailedMessage = "設定を保存できませんでした"

    func observeSeenNews() async {
        await observe(
            dependencies.database.settingUpdates(.whatsNewSeenVersion),
            failure: Self.loadFailedMessage
        ) { version in
            input.seenNews = .loaded(version)
        }
    }

    func save(
        _ key: SettingKey<Bool>,
        to value: Bool
    ) async {
        do {
            try await dependencies.database.setSetting(key, to: value)
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
        }
    }
}
