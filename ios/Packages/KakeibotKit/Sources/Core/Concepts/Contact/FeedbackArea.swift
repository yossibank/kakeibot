public enum FeedbackArea: CaseIterable, Hashable, Sendable {
    case entry
    case home
    case review
    case budget
    case assets
    case widget
    case sync
    case look
}

public extension FeedbackArea {
    var title: String {
        switch self {
        case .entry: "記録の入力"
        case .home: "ホーム"
        case .review: "振り返り"
        case .budget: "予算"
        case .assets: "資産"
        case .widget: "ウィジェット"
        case .sync: "同期と共有"
        case .look: "見た目"
        }
    }
}
