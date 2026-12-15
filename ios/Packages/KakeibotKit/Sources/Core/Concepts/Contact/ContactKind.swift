public enum ContactKind: Hashable, Sendable {
    case request
    case bug
    case question
}

public extension ContactKind {
    var formValue: String {
        switch self {
        case .request: "ご要望"
        case .bug: "不具合の報告"
        case .question: "使い方の質問"
        }
    }
}
