import Foundation
import ModelCheckKit
import Testing

struct StateCheckerTests {
    @Test
    func 正しいStateとInputは通す() {
        #expect(findings().isEmpty)
    }

    @Test
    func publicでないvarは書けても通す() {
        #expect(findings(state: "        var request = PeriodCursor()").isEmpty)
    }

    @Test(arguments: StateCase.state)
    func Stateの直下を見る(_ check: StateCase) {
        expectOne(findings(state: check.member), check)
    }

    @Test(arguments: StateCase.input)
    func Inputの直下を見る(_ check: StateCase) {
        expectOne(findings(input: check.member), check)
    }

    @Test(arguments: StateCase.declaration)
    func Stateの型を見る(_ check: StateCase) {
        expectOne(StateChecker.findings(in: check.member, path: "Model.swift"), check)
    }

    @Test
    func 共通の枠はStateと同じに見る() {
        let source = """
        final class ErrorNoticeState {
            public let notices: Notices
            public internal(set) var isSaving = false
        }
        """

        let found = StateChecker.findings(in: source, path: "ErrorNoticeState.swift")

        #expect(found.map(\.message) == [StateMessage.bare])
    }

    @Test
    func ほかのモデルの同じ名前の型は振る舞いに数えない() {
        let source = """
        final class AssetsModel {
            final class State {
                public private(set) var cursor = Cursor()
                public private(set) var other: RecordsModel.Cursor
            }

            enum Cursor {
                case first
            }
        }

        final class RecordsModel {
            final class State {
                public private(set) var cursor = Cursor()
                public private(set) var made = RecordsModel.Cursor()
            }

            struct Cursor {
                mutating func move() {}
            }
        }
        """

        let found = StateChecker.findings(in: source, path: "Model.swift")

        #expect(found.map(\.line) == [3])
        #expect(found.map(\.message) == [StateMessage.unknown])
    }

    @Test
    func ファイルの無いフォルダは止める() {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let found = StateChecker(root: root.path).findings()

        #expect(found.map(\.path) == StateChecker.folders)
        #expect(Set(found.map(\.message)) == [CheckMessage.empty])
    }

    @Test
    func 見るフォルダを見て行を出す() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let state = Self.source.replacingOccurrences(
            of: "//MEMBER",
            with: "        public internal(set) var isSaving = false"
        )

        defer {
            try? FileManager.default.removeItem(at: root)
        }

        for folder in StateChecker.folders {
            let directory = root.appendingPathComponent(folder)
            try FileManager.default.createDirectory(
                at: directory,
                withIntermediateDirectories: true
            )
            try state.write(
                to: directory.appendingPathComponent("Model.swift"),
                atomically: true,
                encoding: .utf8
            )
        }

        let texts = StateChecker(root: root.path).findings().map(\.text)

        #expect(texts == StateChecker.folders
            .map { "\($0)/Model.swift:16: error: \(StateMessage.bare): isSaving" })
    }
}

private extension StateCheckerTests {
    static let source = """
    public final class EntryModel {
        @MainActor
        @Observable
        final class State: NoticesHolding {
            public var fields = EntryModel.Fields()
            public var presented = Presented()

            public internal(set) var outcome = ScreenOutcome<EntryModel.Outcome>()
            public private(set) var cursor = PeriodCursor()
            public internal(set) var editing: Target?
            @ObservationIgnored private var foreground = ForegroundReturn()

            public let notices: Notices
            public let task = ModelTask()
            public let submodels: Submodels
    //MEMBER
            public let round = ObservationRound()
            public private(set) var launch: Launch

            var isEmpty: Bool {
                fields.amount == 0
            }

            var total: Int {
                fields.amount
            }

            struct Fields {
                var amount = 0
                var walletId: Wallet.ID?
            }

            init() {
                notices = Notices()
            }
        }

        @MainActor
        @Observable
        final class Input {
            public internal(set) var isAvailable = false
            public internal(set) var isFetching = false
            public internal(set) var cardClosed: Bool?
            public internal(set) var latest: AssetsSummary.Input
            public let silenceDuration: TimeInterval
            public let permission = NotificationPermission.allowed
    //INPUT

            var isEmpty: Bool {
                latest.isEmpty
            }
        }

        final class Runtime {
            var silenceTask: Task<Void, Never>?
            var isStarting = false
        }

        struct PeriodCursor {
            var offset = 0

            mutating func move() {}
        }

        enum Target {
            case wallet
        }

        enum Screen {
            case slip
        }

        enum Launch {
            case opening
        }
    }

    extension EntryModel.Launch {
        var isOpening: Bool {
            true
        }
    }

    extension EntryModel.Target {
        func matches() -> Bool {
            true
        }
    }

    public extension EntryModel.State {
        var isFull: Bool {
            total > 0
        }
    }

    private extension EntryModel.State {
        func clear() {}
    }
    """

    func findings(
        state: String = "",
        input: String = ""
    ) -> [CheckFinding] {
        let source = Self.source
            .replacingOccurrences(of: "//MEMBER", with: state)
            .replacingOccurrences(of: "//INPUT", with: input)

        return StateChecker.findings(in: source, path: "Model.swift")
    }

    func expectOne(
        _ found: [CheckFinding],
        _ check: StateCase
    ) {
        #expect(found.map(\.message) == [check.message], "\(check.name)")
    }
}
