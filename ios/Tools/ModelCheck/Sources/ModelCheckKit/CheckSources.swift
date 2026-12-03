import Foundation
import SwiftParser
import SwiftSyntax

struct CheckSources {
    let trees: [(path: String, tree: SourceFileSyntax)]
    let findings: [CheckFinding]
}

extension CheckSources {
    init(
        root: String,
        folder: String
    ) {
        let paths = Self.paths(root: root, folder: folder)
        let sources = paths.map { ($0, Self.source(root: root, path: $0)) }

        let empty = paths.isEmpty ? [Self.finding(CheckMessage.empty, path: folder)] : []

        let unreadable = sources.filter { $0.1 == nil }.map { path, _ in
            Self.finding(CheckMessage.unreadable, path: path)
        }

        self.trees = sources.compactMap { path, source in
            source.map { (path, Parser.parse(source: $0)) }
        }

        self.findings = empty + unreadable
    }
}

private extension CheckSources {
    static func finding(
        _ message: String,
        path: String
    ) -> CheckFinding {
        CheckFinding(
            path: path,
            line: 1,
            message: message,
            name: (path as NSString).lastPathComponent
        )
    }

    static func paths(
        root: String,
        folder: String
    ) -> [String] {
        let directory = (root as NSString).appendingPathComponent(folder)

        let names = FileManager.default.enumerator(atPath: directory)?
            .allObjects as? [String] ?? []

        return names
            .filter { $0.hasSuffix(".swift") }
            .sorted()
            .map { (folder as NSString).appendingPathComponent($0) }
    }

    static func source(
        root: String,
        path: String
    ) -> String? {
        try? String(
            contentsOfFile: (root as NSString).appendingPathComponent(path),
            encoding: .utf8
        )
    }
}
