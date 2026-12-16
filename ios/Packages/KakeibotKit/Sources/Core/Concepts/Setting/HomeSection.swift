public enum HomeSection: String, CaseIterable, Codable, Identifiable, Sendable {
    case customize
    case budget
    case templates
    case recent
    case bills
    case stamps
    case rewards
    case wallets
    case breakdown
    case week

    public static let standard: [Self] = [.budget, .customize, .templates, .recent]
}

public extension HomeSection {
    var id: Self {
        self
    }
}
