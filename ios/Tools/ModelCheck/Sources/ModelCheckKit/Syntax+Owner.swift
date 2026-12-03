import SwiftSyntax

extension Syntax {
    var ownerName: String? {
        var parent = parent

        while let current = parent {
            if let extensionDecl = current.as(ExtensionDeclSyntax.self) {
                return extensionDecl.extendedType.unwrappedName
            }

            if let named = current.asProtocol(NamedDeclSyntax.self), current.is(DeclSyntax.self) {
                return named.name.text
            }

            parent = current.parent
        }

        return nil
    }
}
