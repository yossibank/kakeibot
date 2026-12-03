import SwiftSyntax

extension ExprSyntax {
    var taskName: String? {
        if isTaskType {
            return "Task"
        }

        guard let member = self.as(MemberAccessExprSyntax.self),
              member.declName.baseName.text == "detached", member.base?.isTaskType == true else {
            return nil
        }

        return "Task.detached"
    }
}

private extension ExprSyntax {
    var isTaskType: Bool {
        if let generic = self.as(GenericSpecializationExprSyntax.self) {
            return generic.expression.isTaskType
        }

        return self.as(DeclReferenceExprSyntax.self)?.baseName.text == "Task"
    }
}
