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
        case .sync: "例：家族の iPhone に、昨日の記録が表示されない"
        case .widget: "例：記録しても、ホーム画面の数字が変わらない"
        case .amount: "例：口座の残高が、通帳と 1,000 円ずれている"
        case .usage: "例：先月の残りを、今月の予算に足せますか"
        case .other: "どんなことでも書いてください"
        }
    }

    var tips: [String] {
        switch self {
        case .saving: ["アプリを最新の版に更新してください", "端末の空き容量が足りているか確認してください"]

        case .sync: [
                "どの端末も同じ Apple アカウントで iCloud にサインインしているか確認してください",
                "設定の「同期と共有」で、同期がオンになっているか確認してください",
                "アプリを一度終了して、開き直してください"
            ]

        case .widget: ["ウィジェットを一度外して、置き直してください", "設定の「ウィジェットの置き方」も参考にしてください"]

        case .amount: ["口座の最初の残高と、振替の記録を確認してください"]

        case .usage, .other: []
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
