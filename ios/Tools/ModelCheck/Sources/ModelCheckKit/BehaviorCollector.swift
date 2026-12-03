import SwiftSyntax

final class BehaviorCollector: SyntaxVisitor {
    private var nested: Set<String> = []
    private var functional: Set<String> = []

    init() {
        super.init(viewMode: .sourceAccurate)
    }

    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind {
        collect(name: node.name.text, members: node.memberBlock, node: Syntax(node))
        return .visitChildren
    }

    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        collect(name: node.name.text, members: node.memberBlock, node: Syntax(node))
        return .visitChildren
    }

    override func visit(_ node: EnumDeclSyntax) -> SyntaxVisitorContinueKind {
        collect(name: node.name.text, members: node.memberBlock, node: Syntax(node))
        return .visitChildren
    }

    override func visit(_ node: ExtensionDeclSyntax) -> SyntaxVisitorContinueKind {
        if let name = node.extendedType.qualifiedName, node.memberBlock.hasFunction {
            functional.insert(name)
        }

        return .visitChildren
    }
}

extension BehaviorCollector {
    var behaviors: Set<String> {
        nested.intersection(functional)
    }
}

private extension BehaviorCollector {
    static let owners = ["Model", "Flow"]

    func collect(
        name: String,
        members: MemberBlockSyntax,
        node: Syntax
    ) {
        let owner = node.ownerName
        let qualified = owner.map { "\($0).\(name)" } ?? name

        if let owner, Self.owners.contains(where: owner.hasSuffix) {
            nested.insert(qualified)
        }

        if members.hasFunction {
            functional.insert(qualified)
        }
    }
}

private extension MemberBlockSyntax {
    var hasFunction: Bool {
        members.contains { member in
            if member.decl.is(FunctionDeclSyntax.self) {
                return true
            }

            guard let variable = member.decl.as(VariableDeclSyntax.self) else {
                return false
            }

            return variable.bindings.contains { $0.accessorBlock != nil }
        }
    }
}
