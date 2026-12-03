import SwiftSyntax

extension TypeSyntax {
    var isBare: Bool {
        if let optional = self.as(OptionalTypeSyntax.self) {
            return optional.wrappedType.isBare
        }

        if let optional = self.as(ImplicitlyUnwrappedOptionalTypeSyntax.self) {
            return optional.wrappedType.isBare
        }

        if let array = self.as(ArrayTypeSyntax.self) {
            return array.element.isBare
        }

        if self.is(DictionaryTypeSyntax.self) {
            return true
        }

        if let tuple = self.as(TupleTypeSyntax.self) {
            return tuple.elements.count != 1 || tuple.elements.contains { $0.type.isBare }
        }

        guard let (name, arguments) = named else {
            return false
        }

        return Self.isBare(name: name, arguments: arguments)
    }

    var unwrappedName: String? {
        if let optional = self.as(OptionalTypeSyntax.self) {
            return optional.wrappedType.unwrappedName
        }

        return named?.name
    }

    var ownerName: String? {
        if let optional = self.as(OptionalTypeSyntax.self) {
            return optional.wrappedType.ownerName
        }

        return self.as(MemberTypeSyntax.self)?.baseType.named?.name
    }

    var qualifiedName: String? {
        guard let name = unwrappedName else {
            return nil
        }

        return ownerName.map { "\($0).\(name)" } ?? name
    }

    var identifierNames: [String] {
        tokens(viewMode: .sourceAccurate).compactMap { token in
            guard case let .identifier(text) = token.tokenKind,
                  token.nextToken(viewMode: .sourceAccurate)?.tokenKind != .period else {
                return nil
            }

            return text
        }
    }

    static func isBare(
        name: String,
        arguments: [TypeSyntax]
    ) -> Bool {
        if StateTypes.wrappers.contains(name) {
            return arguments.first?.isBare ?? true
        }

        return StateTypes.bare.contains(name)
    }
}

private extension TypeSyntax {
    var named: (name: String, arguments: [TypeSyntax])? {
        if let identifier = self.as(IdentifierTypeSyntax.self) {
            return (identifier.name.text, identifier.genericArgumentClause.typeArguments)
        }

        if let member = self.as(MemberTypeSyntax.self) {
            return (member.name.text, member.genericArgumentClause.typeArguments)
        }

        return nil
    }
}

extension GenericArgumentClauseSyntax? {
    var typeArguments: [TypeSyntax] {
        guard let self else {
            return []
        }

        return self.arguments.compactMap { argument in
            if case let .type(type) = argument.argument {
                type
            } else {
                nil
            }
        }
    }
}
