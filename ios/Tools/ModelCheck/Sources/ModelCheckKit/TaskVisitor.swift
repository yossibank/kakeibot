import SwiftSyntax

final class TaskVisitor: SyntaxVisitor {
    private(set) var findings: [CheckFinding] = []

    let path: String
    let converter: SourceLocationConverter

    private var allowed: Int

    init(
        path: String,
        tree: SourceFileSyntax,
        allowed: Int
    ) {
        self.path = path
        self.converter = SourceLocationConverter(fileName: path, tree: tree)
        self.allowed = allowed

        super.init(viewMode: .sourceAccurate)
    }

    override func visit(_ node: FunctionCallExprSyntax) -> SyntaxVisitorContinueKind {
        guard let name = node.calledExpression.taskName, !node.hasTaskOwner(name: name) else {
            return .visitChildren
        }

        guard allowed == 0 else {
            allowed -= 1
            return .visitChildren
        }

        findings.append(CheckFinding(
            path: path,
            line: node.startLocation(converter: converter).line,
            message: BoundaryMessage.task,
            name: name
        ))

        return .visitChildren
    }
}
