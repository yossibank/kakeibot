import Foundation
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
    ) -> [StateFinding] {
        let tree = Parser.parse(source: source)
        return findings(in: tree, path: path, behaviors: behaviors(in: [tree]))
    }

    func findings() -> [StateFinding] {
        let folders = Self.folders.map { ($0, paths(in: $0)) }
        let sources = folders.flatMap(\.1).map { ($0, source(at: $0)) }

        let trees = sources.compactMap { path, source in
            source.map { (path, Parser.parse(source: $0)) }
        }

        let behaviors = Self.behaviors(in: trees.map(\.1))

        let empty = folders.filter(\.1.isEmpty).map { folder, _ in
            Self.finding(StateMessage.empty, path: folder)
        }

        let unreadable = sources.filter { $0.1 == nil }.map { path, _ in
            Self.finding(StateMessage.unreadable, path: path)
        }

        let found = trees.flatMap { path, tree in
            Self.findings(in: tree, path: path, behaviors: behaviors)
        }

        return empty + unreadable + found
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

    static func finding(
        _ message: String,
        path: String
    ) -> StateFinding {
        StateFinding(
            path: path,
            line: 1,
            message: message,
            name: (path as NSString).lastPathComponent
        )
    }

    func paths(in folder: String) -> [String] {
        let directory = (root as NSString).appendingPathComponent(folder)

        let names = FileManager.default.enumerator(atPath: directory)?
            .allObjects as? [String] ?? []

        return names
            .filter { $0.hasSuffix(".swift") }
            .sorted()
            .map { (folder as NSString).appendingPathComponent($0) }
    }

    func source(at path: String) -> String? {
        try? String(
            contentsOfFile: (root as NSString).appendingPathComponent(path),
            encoding: .utf8
        )
    }
}
