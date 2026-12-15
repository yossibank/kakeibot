public enum SupportTopic: CaseIterable, Hashable, Sendable {
    case saving
    case sync
    case widget
    case amount
    case usage
    case other
}

public extension SupportTopic {
    var title: String {
        switch self {
        case .saving: "記録が保存できない"
        case .sync: "同期・共有がうまくいかない"
        case .widget: "ウィジェットが更新されない"
        case .amount: "金額や残高が合わない"
        case .usage: "使い方を知りたい"
        case .other: "そのほか"
        }
    }

    var placeholder: String {
        switch self {
        case .saving: "例：カードを選んで保存すると、アプリが閉じる"
        case .sync: "例：家族の iPhone に、昨日の記録が出てこない"
        case .widget: "例：記録しても、ホーム画面の数字が変わらない"
        case .amount: "例：口座の残高が、通帳と 1,000 円ずれている"
        case .usage: "例：先月の残りを、今月の予算に足せますか"
        case .other: "どんなことでも書いてください"
        }
    }

    var kind: ContactKind {
        self == .usage ? .question : .bug
    }

    var asksSince: Bool {
        self != .usage && self != .other
    }

    var needsText: Bool {
        !asksSince
    }
}
