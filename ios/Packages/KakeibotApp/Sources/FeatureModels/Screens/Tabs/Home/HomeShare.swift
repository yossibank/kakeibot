import Core

public struct HomeShare: Identifiable, Equatable, Sendable {
    public let id: EntryCategory.ID?
    public let name: String
    public let icon: Icon?
    public let amount: Int
    public let ratio: Double
}
