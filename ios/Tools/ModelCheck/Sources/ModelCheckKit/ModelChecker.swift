public struct ModelChecker {
    public let root: String

    public init(root: String) {
        self.root = root
    }
}

public extension ModelChecker {
    func findings() -> [CheckFinding] {
        StateChecker(root: root).findings() + BoundaryChecker(root: root).findings()
    }
}
