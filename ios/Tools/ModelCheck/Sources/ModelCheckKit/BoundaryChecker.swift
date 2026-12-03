import SwiftParser
import SwiftSyntax

public struct BoundaryChecker {
    public static let chainLimit = 4
    public static let modelFolder = "ios/Packages/KakeibotApp/Sources/FeatureModels"

    public static let viewFolders = [
        "ios/Packages/KakeibotApp/Sources/Features",
        "ios/Packages/KakeibotApp/Sources/AppFeature"
    ]

    public static let allowedTasks = [
        "\(modelFolder)/Shared/Model/ObservationRound.swift": 1,
        "\(modelFolder)/Screens/Entry/Voice/EntryVoiceListener.swift": 1
    ]

    public let root: String

    public init(root: String) {
        self.root = root
    }
}

public extension BoundaryChecker {
    static func chainFindings(
        in source: String,
        path: String
    ) -> [CheckFinding] {
        chainFindings(in: Parser.parse(source: source), path: path)
    }

    static func taskFindings(
        in source: String,
        path: String
    ) -> [CheckFinding] {
        taskFindings(in: Parser.parse(source: source), path: path)
    }

    func findings() -> [CheckFinding] {
        let views = Self.viewFolders.map { CheckSources(root: root, folder: $0) }
        let models = CheckSources(root: root, folder: Self.modelFolder)

        let chains = views.flatMap(\.trees).flatMap { path, tree in
            Self.chainFindings(in: tree, path: path)
        }

        let tasks = models.trees.flatMap { path, tree in
            Self.taskFindings(in: tree, path: path)
        }

        return views.flatMap(\.findings) + chains + models.findings + tasks
    }
}

private extension BoundaryChecker {
    static func chainFindings(
        in tree: SourceFileSyntax,
        path: String
    ) -> [CheckFinding] {
        let visitor = ChainVisitor(path: path, tree: tree)
        visitor.walk(tree)
        return visitor.findings
    }

    static func taskFindings(
        in tree: SourceFileSyntax,
        path: String
    ) -> [CheckFinding] {
        let visitor = TaskVisitor(path: path, tree: tree, allowed: allowedTasks[path] ?? 0)
        visitor.walk(tree)
        return visitor.findings
    }
}
