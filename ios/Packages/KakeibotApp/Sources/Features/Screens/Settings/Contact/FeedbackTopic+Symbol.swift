import Core

extension FeedbackTopic {
    var systemImage: String {
        switch self {
        case .wish: "lightbulb"
        case .trouble: "wrench.adjustable"
        case .praise: "heart"
        case .other: "ellipsis"
        }
    }
}
