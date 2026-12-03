import SwiftSyntax

final class ChainVisitor: SyntaxVisitor {
    private(set) var findings: [CheckFinding] = []

    let path: String
    let converter: SourceLocationConverter

    init(
        path: String,
        tree: SourceFileSyntax
    ) {
        self.path = path
        self.converter = SourceLocationConverter(fileName: path, tree: tree)

        super.init(viewMode: .sourceAccurate)
    }

    override func visit(_ node: MemberAccessExprSyntax) -> SyntaxVisitorContinueKind {
        let line = node.startLocation(converter: converter).line

        guard ExprSyntax(node).isChainEnd, findings.last?.line != line,
              let chain = Self.deepChain(in: ExprSyntax(node).chainLinks) else {
            return .visitChildren
        }

        findings.append(CheckFinding(
            path: path,
            line: line,
            message: BoundaryMessage.chain,
            name: chain
        ))

        return .visitChildren
    }
}

private extension ChainVisitor {
    static func deepChain(in links: [ChainLink]) -> String? {
        guard let start = links.firstIndex(where: { $0.name == "state" && $0.hasBase }) else {
            return nil
        }

        let names = links[(start + 1)...].map(\.name)

        guard names.count >= BoundaryChecker.chainLimit else {
            return nil
        }

        return (["state"] + names).joined(separator: ".")
    }
}
