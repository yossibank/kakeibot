public struct CheckFinding: Equatable, Sendable {
    public let path: String
    public let line: Int
    public let message: String
    public let name: String
}

public extension CheckFinding {
    var text: String {
        "\(path):\(line): error: \(message): \(name)"
    }
}
