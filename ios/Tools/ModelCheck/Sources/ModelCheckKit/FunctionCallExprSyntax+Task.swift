import SwiftSyntax

extension FunctionCallExprSyntax {
    func hasTaskOwner(name: String) -> Bool {
        isHeldByRuntime || (name == "Task.detached" && isAwaited) || isReturnedTask
    }
}

private extension FunctionCallExprSyntax {
    var isHeldByRuntime: Bool {
        guard let elements = parent?.as(ExprListSyntax.self).map(Array.init),
              let index = elements.firstIndex(where: { $0.id == id }), index >= 2,
              elements[index - 1].is(AssignmentExprSyntax.self),
              let target = elements[index - 2].as(MemberAccessExprSyntax.self) else {
            return false
        }

        return target.base?.chainLinks.last?.name == "runtime"
    }

    var isAwaited: Bool {
        var current = parent

        while let node = current, !node.is(CodeBlockItemSyntax.self) {
            if node.is(AwaitExprSyntax.self) {
                return true
            }

            current = node.parent
        }

        return false
    }

    var isReturnedTask: Bool {
        var current = parent

        while let node = current {
            if let function = node.as(FunctionDeclSyntax.self) {
                let type = function.signature.returnClause?.type.trimmedDescription ?? ""
                return type.hasPrefix("Task<")
            }

            current = node.parent
        }

        return false
    }
}
