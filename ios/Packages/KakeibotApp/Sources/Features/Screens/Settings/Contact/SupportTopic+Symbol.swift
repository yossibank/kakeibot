import Core

extension SupportTopic {
    var systemImage: String {
        switch self {
        case .saving: "square.and.arrow.down"
        case .sync: "icloud"
        case .widget: "square.grid.2x2"
        case .amount: "yensign"
        case .usage: "book"
        case .other: "ellipsis"
        }
    }
}
