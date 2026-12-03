import SwiftParser
import SwiftSyntax

public struct StateChecker {
    public static let folders = [
        "ios/Packages/KakeibotApp/Sources/FeatureModels",
        "ios/Packages/KakeibotApp/Sources/AppFeature",
        "ios/Packages/KakeibotApp/Sources/Features/Screens/WhatsNew/Model"
    ]

    public let root: String

    public init(root: String) {
        self.root = root
    }
}

public extension StateChecker {
    static func findings(
        in source: String,
        path: String
    ) -> [CheckFinding] {
        let tree = Parser.parse(source: source)
        return findings(in: tree, path: path, behaviors: behaviors(in: [tree]))
    }

    func findings() -> [CheckFinding] {
        let sources = Self.folders.map { CheckSources(root: root, folder: $0) }
        let trees = sources.flatMap(\.trees)
        let behaviors = Self.behaviors(in: trees.map(\.tree))

        let found = trees.flatMap { path, tree in
            Self.findings(in: tree, path: path, behaviors: behaviors)
        }

        return sources.flatMap(\.findings) + found
    }
}

private extension StateChecker {
    static func behaviors(in trees: [SourceFileSyntax]) -> Set<String> {
        let collector = BehaviorCollector()
        trees.forEach { collector.walk($0) }
        return collector.behaviors
    }

    static func findings(
        in tree: SourceFileSyntax,
        path: String,
        behaviors: Set<String>
    ) -> [CheckFinding] {
        let visitor = StateVisitor(path: path, tree: tree, behaviors: behaviors)
        visitor.walk(tree)
        return visitor.findings
    }
}
