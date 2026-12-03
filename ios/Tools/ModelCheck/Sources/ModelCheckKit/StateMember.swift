import SwiftSyntax

struct StateMember {
    let name: String
    let line: Int
    let isVar: Bool
    let type: TypeSyntax?
    let initial: ExprSyntax?
    let modifiers: DeclModifierListSyntax
    let attributes: AttributeListSyntax
}

extension StateMember {
    var typeNames: Set<String> {
        var names = type.map { Set($0.identifierNames) } ?? []

        if let called = initial?.calledName {
            names.insert(called)
        }

        return names
    }

    var mainTypeName: String? {
        type?.unwrappedName ?? initial?.calledName
    }

    var mainTypeOwner: String? {
        if let type {
            return type.ownerName
        }

        return initial?.calledOwner
    }

    var isBare: Bool {
        if let type {
            return type.isBare
        }

        return initial?.isBare ?? false
    }

    var isBool: Bool {
        if let type {
            return type.unwrappedName == "Bool"
        }

        return initial?.is(BooleanLiteralExprSyntax.self) ?? false
    }

    var isIgnored: Bool {
        attributes.contains { element in
            element.as(AttributeSyntax.self)?.attributeName.trimmedDescription == "ObservationIgnored"
        }
    }

    var isPublic: Bool {
        modifiers.contains { modifier in
            [.keyword(.public), .keyword(.open)].contains(modifier.name.tokenKind)
        }
    }

    var limitsSetter: Bool {
        modifiers.contains { $0.detail?.detail.text == "set" }
    }

    static func members(
        of declaration: VariableDeclSyntax,
        converter: SourceLocationConverter
    ) -> [StateMember] {
        guard !declaration.modifiers.contains(where: { $0.name.tokenKind == .keyword(.static) })
        else {
            return []
        }

        let line = declaration.bindingSpecifier.startLocation(converter: converter).line

        return declaration.bindings.compactMap { binding in
            guard let pattern = binding.pattern.as(IdentifierPatternSyntax.self),
                  binding.isStored else {
                return nil
            }

            return StateMember(
                name: pattern.identifier.text,
                line: line,
                isVar: declaration.bindingSpecifier.tokenKind == .keyword(.var),
                type: binding.typeAnnotation?.type,
                initial: binding.initializer?.value,
                modifiers: declaration.modifiers,
                attributes: declaration.attributes
            )
        }
    }
}

private extension PatternBindingSyntax {
    var isStored: Bool {
        switch accessorBlock?.accessors {
        case .none:
            true
        case .getter:
            false
        case let .accessors(accessors):
            accessors
                .allSatisfy {
                    [.keyword(.willSet), .keyword(.didSet)].contains($0.accessorSpecifier.tokenKind)
                }
        }
    }
}
