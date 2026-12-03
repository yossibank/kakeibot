import ModelCheckKit
import Testing

struct StateCase: Sendable, CustomTestStringConvertible {
    let name: String
    let member: String
    let message: String
}

extension StateCase {
    static let state = [
        StateCase(
            name: "裸の Bool",
            member: "        public internal(set) var isSaving = false",
            message: StateMessage.bare
        ),
        StateCase(
            name: "裸の Optional の文字列",
            member: "        public internal(set) var memo: String?",
            message: StateMessage.bare
        ),
        StateCase(
            name: "裸の ID の配列",
            member: "        public internal(set) var ids: [Wallet.ID] = []",
            message: StateMessage.bare
        ),
        StateCase(
            name: "裸の日付",
            member: "        public let today: Date",
            message: StateMessage.bare
        ),
        StateCase(
            name: "裸の Identifier の Set",
            member: "        public let ids: Set<Identifier<Wallet>>",
            message: StateMessage.bare
        ),
        StateCase(
            name: "型の無い日付",
            member: "        public private(set) var start = Date()",
            message: StateMessage.bare
        ),
        StateCase(
            name: "型の無い文字",
            member: "        public private(set) var text = String()",
            message: StateMessage.bare
        ),
        StateCase(
            name: "型の無い UUID",
            member: "        public let token = UUID()",
            message: StateMessage.bare
        ),
        StateCase(
            name: "型の無い ID の Set",
            member: "        public private(set) var ids = Set<Wallet.ID>()",
            message: StateMessage.bare
        ),
        StateCase(
            name: "型の無い今の日付",
            member: "        public let now = Date.now",
            message: StateMessage.bare
        ),
        StateCase(
            name: "型の無い数",
            member: "        public let count = -1",
            message: StateMessage.bare
        ),
        StateCase(
            name: "辞書",
            member: "        public private(set) var totals: [Wallet.ID: Int] = [:]",
            message: StateMessage.bare
        ),
        StateCase(
            name: "型の無い辞書",
            member: "        public private(set) var totals = [String: Int]()",
            message: StateMessage.bare
        ),
        StateCase(
            name: "Dictionary の型",
            member: "        public let totals: Dictionary<String, Int>",
            message: StateMessage.bare
        ),
        StateCase(
            name: "組",
            member: "        public let range: (Int, Int)",
            message: StateMessage.bare
        ),
        StateCase(
            name: "直下のエラー",
            member: "        public let error = ErrorNotice()",
            message: StateMessage.notice
        ),
        StateCase(
            name: "直下の取り消し",
            member: "        public let deletion: UndoNotice<Deletion>",
            message: StateMessage.notice
        ),
        StateCase(
            name: "直下の時間で消える印",
            member: "        public let added: TimedNotice<Int>",
            message: StateMessage.notice
        ),
        StateCase(
            name: "errorNotice の名前",
            member: "        public let errorNotice: Notice",
            message: StateMessage.notice
        ),
        StateCase(
            name: "直下の Shown",
            member: "        public let sheet = Shown<Sheet>()",
            message: StateMessage.shown
        ),
        StateCase(
            name: "直下の電卓",
            member: "        public let calculator = AmountCalculator()",
            message: StateMessage.submodel
        ),
        StateCase(
            name: "直下のモデル",
            member: "        public let item: EntryItemModel",
            message: StateMessage.submodel
        ),
        StateCase(
            name: "#if の中の裸の値",
            member: "        #if DEBUG\n        public internal(set) var isDebug = false\n        #endif",
            message: StateMessage.bare
        ),
        StateCase(
            name: "Core の enum",
            member: "        public internal(set) var type: Entry.Kind",
            message: StateMessage.unknown
        ),
        StateCase(
            name: "関数の無い入れ子の enum",
            member: "        public internal(set) var screen: Screen",
            message: StateMessage.unknown
        ),
        StateCase(
            name: "型の分からない値",
            member: "        public internal(set) var page = .welcome",
            message: StateMessage.unknown
        ),
        StateCase(
            name: "外から書ける var",
            member: "        public var cursor = PeriodCursor()",
            message: StateMessage.writable
        )
    ]

    static let input = [
        StateCase(
            name: "Input の Task",
            member: "        @ObservationIgnored var silenceTask: Task<Void, Never>?",
            message: StateMessage.handle
        ),
        StateCase(
            name: "Input の Task を作る値",
            member: "        var refresh = Task {}",
            message: StateMessage.handle
        ),
        StateCase(
            name: "Input の離れた Task",
            member: "        var refresh = Task.detached {}",
            message: StateMessage.handle
        ),
        StateCase(
            name: "Input の ModelTask",
            member: "        let loading: ModelTask<Work>",
            message: StateMessage.handle
        ),
        StateCase(
            name: "Input の実行中の印",
            member: "        @ObservationIgnored var isRefreshing = false",
            message: StateMessage.mark
        ),
        StateCase(
            name: "Input の走らせ直す印",
            member: "        var needsRefresh: Bool = false",
            message: StateMessage.mark
        ),
        StateCase(
            name: "Input の型の付いた印",
            member: "        public internal(set) var isSaving: Bool",
            message: StateMessage.mark
        ),
        StateCase(
            name: "Input の見ない Bool",
            member: "        @ObservationIgnored\n        var isReady = false",
            message: StateMessage.mark
        ),
        StateCase(
            name: "Input の見ない値",
            member: "        @ObservationIgnored var latest: AssetsSummary.Input",
            message: StateMessage.ignored
        )
    ]

    static let declaration = [
        StateCase(
            name: "struct の State",
            member: "struct State {\n    var count: Int\n}",
            message: StateMessage.structState
        ),
        StateCase(
            name: "名前の付いた State の class",
            member: "final class DraftState {\n    var count = 0\n}",
            message: StateMessage.namedState
        ),
        StateCase(
            name: "State の関数",
            member: "final class State {\n    func open() {}\n}",
            message: StateMessage.function
        ),
        StateCase(
            name: "State の拡張の関数",
            member: "extension EntryModel.State {\n    func open() {}\n}",
            message: StateMessage.function
        ),
        StateCase(
            name: "State の拡張の書ける計算プロパティ",
            member: "extension EntryModel.State {\n    var total: Int {\n        get { 0 }\n        set {}\n    }\n}",
            message: StateMessage.function
        ),
        StateCase(
            name: "共通の State の拡張の関数",
            member: "extension SettingsBoardState {\n    func open() {}\n}",
            message: StateMessage.function
        )
    ]

    var testDescription: String {
        name
    }
}
