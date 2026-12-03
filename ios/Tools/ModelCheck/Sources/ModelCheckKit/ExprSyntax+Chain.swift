import SwiftSyntax

extension ExprSyntax {
    var isChainEnd: Bool {
        guard let parent = parent?.as(ExprSyntax.self) else {
            return true
        }

        if let member = parent.as(MemberAccessExprSyntax.self) {
            return member.base?.id != id
        }

        return parent.chainInner?.id == id ? parent.isChainEnd : true
    }

    var chainLinks: [ChainLink] {
        if let member = self.as(MemberAccessExprSyntax.self) {
            let link = ChainLink(name: member.declName.baseName.text, hasBase: member.base != nil)
            return (member.base?.chainLinks ?? []) + [link]
        }

        if let reference = self.as(DeclReferenceExprSyntax.self) {
            return [ChainLink(name: reference.baseName.text, hasBase: false)]
        }

        return chainInner?.chainLinks ?? []
    }
}

private extension ExprSyntax {
    var chainInner: ExprSyntax? {
        if let call = self.as(FunctionCallExprSyntax.self) {
            return call.calledExpression
        }

        if let call = self.as(SubscriptCallExprSyntax.self) {
            return call.calledExpression
        }

        if let optional = self.as(OptionalChainingExprSyntax.self) {
            return optional.expression
        }

        return self.as(ForceUnwrapExprSyntax.self)?.expression
    }
}
