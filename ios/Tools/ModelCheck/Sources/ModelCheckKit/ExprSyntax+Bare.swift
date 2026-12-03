import SwiftSyntax

extension ExprSyntax {
    var isBare: Bool {
        if isLiteral {
            return true
        }

        if let prefix = self.as(PrefixOperatorExprSyntax.self) {
            return prefix.expression.isBare
        }

        if let tuple = self.as(TupleExprSyntax.self) {
            return tuple.elements.count != 1 || tuple.elements.contains { $0.expression.isBare }
        }

        if let call = self.as(FunctionCallExprSyntax.self) {
            return call.calledExpression.createsBare
        }

        if let member = self.as(MemberAccessExprSyntax.self), let base = member.base {
            return base.createsBare
        }

        return false
    }

    var calledName: String? {
        self.as(FunctionCallExprSyntax.self)?.calledExpression.typeName
    }

    var calledOwner: String? {
        self.as(FunctionCallExprSyntax.self)?.calledExpression.typeOwner
    }
}

private extension ExprSyntax {
    var isLiteral: Bool {
        let literals: [SyntaxKind] = [
            .booleanLiteralExpr,
            .integerLiteralExpr,
            .floatLiteralExpr,
            .stringLiteralExpr,
            .arrayExpr,
            .dictionaryExpr
        ]

        return literals.contains(kind)
    }

    var typeName: String? {
        if let reference = self.as(DeclReferenceExprSyntax.self) {
            return reference.baseName.text
        }

        if let generic = self.as(GenericSpecializationExprSyntax.self) {
            return generic.expression.typeName
        }

        if let member = self.as(MemberAccessExprSyntax.self) {
            let name = member.declName.baseName.text
            return name.first?.isUppercase == true ? name : member.base?.typeName
        }

        return nil
    }

    var typeOwner: String? {
        if let generic = self.as(GenericSpecializationExprSyntax.self) {
            return generic.expression.typeOwner
        }

        guard let member = self.as(MemberAccessExprSyntax.self) else {
            return nil
        }

        let name = member.declName.baseName.text

        return name.first?.isUppercase == true ? member.base?.typeName : member.base?.typeOwner
    }

    var createsBare: Bool {
        if self.is(DictionaryExprSyntax.self) {
            return true
        }

        if let array = self.as(ArrayExprSyntax.self) {
            return array.elements.contains { $0.expression.createsBare }
        }

        if let reference = self.as(DeclReferenceExprSyntax.self) {
            return TypeSyntax.isBare(name: reference.baseName.text, arguments: [])
        }

        if let generic = self.as(GenericSpecializationExprSyntax.self),
           let name = generic.expression.typeName {
            return TypeSyntax.isBare(
                name: name,
                arguments: Optional(generic.genericArgumentClause).typeArguments
            )
        }

        if let member = self.as(MemberAccessExprSyntax.self), let base = member.base {
            let name = member.declName.baseName.text

            return name == "init"
                ? base.createsBare
                : TypeSyntax.isBare(name: name, arguments: []) || base.createsBare
        }

        return false
    }
}
