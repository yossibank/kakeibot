import Core

public struct HomeWalletBalance: Identifiable, Equatable, Sendable {
    public let id: Wallet.ID
    public let name: String
    public let icon: Icon?
    public let balance: Int
}
