public enum FeedbackTopic: CaseIterable, Hashable, Sendable {
    case wish
    case trouble
    case praise
    case other
}

public extension FeedbackTopic {
    var title: String {
        switch self {
        case .wish: "ほしい機能"
        case .trouble: "使いにくいところ"
        case .praise: "気に入っているところ"
        case .other: "そのほか"
        }
    }

    var detail: String {
        switch self {
        case .wish: "こんなことができたら"
        case .trouble: "もっとこうしてほしい"
        case .praise: "よかったところを教えて"
        case .other: "何でもどうぞ"
        }
    }

    var placeholder: String {
        switch self {
        case .wish: "例：カテゴリごとに、去年の同じ月と比べたい"
        case .trouble: "例：記録を消す時、確認が多くて手間です"
        case .praise: "例：月末の振り返りが楽しみになりました"
        case .other: "自由に書いてください"
        }
    }

    var starters: [String] {
        switch self {
        case .wish: ["できたらうれしい", "で使いたい", "ほかのアプリでは"]
        case .trouble: ["の時に困る", "が分かりにくい", "だと助かる"]
        case .praise: ["が好き", "で助かっている"]
        case .other: ["について"]
        }
    }
}
