public enum SupportSince: CaseIterable, Hashable, Sendable {
    case today
    case fewDays
    case update
    case always
}

public extension SupportSince {
    var title: String {
        switch self {
        case .today: "今日から"
        case .fewDays: "数日前から"
        case .update: "アップデートしてから"
        case .always: "前からずっと"
        }
    }
}
