import Foundation
import SwiftParser
import SwiftSyntax

public struct StateChecker {
    public static let folders = [
        "ios/Packages/KakeibotApp/Sources/FeatureModels",
        "ios/Packages/KakeibotApp/Sources/AppFeature"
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
    ) -> [StateFinding] {
        let tree = Parser.parse(source: source)
        return findings(in: tree, path: path, behaviors: behaviors(in: [tree]))
    }

    func findings() -> [StateFinding] {
        let trees = paths().map { path in
            let source = (try? String(
                contentsOfFile: (root as NSString).appendingPathComponent(path),
                encoding: .utf8
            )) ?? ""

            return (path, Parser.parse(source: source))
        }

        let behaviors = Self.behaviors(in: trees.map(\.1))

        return trees.flatMap { path, tree in
            Self.findings(in: tree, path: path, behaviors: behaviors)
        }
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
    ) -> [StateFinding] {
        let visitor = StateVisitor(path: path, tree: tree, behaviors: behaviors)
        visitor.walk(tree)
        return visitor.findings
    }

    func paths() -> [String] {
        Self.folders.flatMap { folder in
            let directory = (root as NSString).appendingPathComponent(folder)

            let names = FileManager.default.enumerator(atPath: directory)?
                .allObjects as? [String] ?? []

            return names
                .filter { $0.hasSuffix(".swift") }
                .sorted()
                .map { (folder as NSString).appendingPathComponent($0) }
        }
    }
}
