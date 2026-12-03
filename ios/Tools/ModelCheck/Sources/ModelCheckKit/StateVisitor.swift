import SwiftSyntax

final class StateVisitor: SyntaxVisitor {
    private(set) var findings: [CheckFinding] = []

    let path: String
    let converter: SourceLocationConverter
    let behaviors: Set<String>

    init(
        path: String,
        tree: SourceFileSyntax,
        behaviors: Set<String>
    ) {
        self.path = path
        self.converter = SourceLocationConverter(fileName: path, tree: tree)
        self.behaviors = behaviors

        super.init(viewMode: .sourceAccurate)
    }

    override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        let name = node.name.text

        if name == "State" || StateTypes.sharedStates.contains(name) {
            let owner = Syntax(node).ownerName
            members(of: node.memberBlock).forEach { checkState($0, owner: owner) }
            checkFunctions(in: node.memberBlock, isPrivate: false)
        } else if name == "Input" {
            members(of: node.memberBlock).forEach(checkInput)
        } else if name.hasSuffix("State") {
            report(StateMessage.namedState, name: name, at: node.classKeyword)
        }

        return .visitChildren
    }

    override func visit(_ node: ExtensionDeclSyntax) -> SyntaxVisitorContinueKind {
        let parts = node.extendedType.trimmedDescription.split(separator: ".")
        let isState = parts.count > 1 && parts.last == "State"
        let shared = StateTypes.sharedStates.union(StateTypes.stateProtocols)
        let isShared = parts.count == 1 && shared.contains(String(parts[0]))

        if isState || isShared {
            checkFunctions(in: node.memberBlock, isPrivate: node.modifiers.isPrivate)
        }

        return .visitChildren
    }

    override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind {
        if node.name.text == "State" {
            report(StateMessage.structState, name: node.name.text, at: node.structKeyword)
        }

        return .visitChildren
    }
}

private extension StateVisitor {
    static func inputMessage(for member: StateMember) -> String? {
        let isHandle = member.typeNames.contains { name in
            StateTypes.handles.contains(name) || name.hasSuffix("Task")
        }

        if isHandle {
            return StateMessage.handle
        }

        let isMark = StateTypes.marks.contains(member.name) || member.name.isNeedsName

        if member.isBool, isMark || member.isIgnored {
            return StateMessage.mark
        }

        guard member.isVar, member.isIgnored else {
            return nil
        }

        return StateMessage.ignored
    }

    func members(of block: MemberBlockSyntax) -> [StateMember] {
        members(in: block.members)
    }

    func members(in list: MemberBlockItemListSyntax) -> [StateMember] {
        list.flatMap { item in
            if let variable = item.decl.as(VariableDeclSyntax.self) {
                return StateMember.members(of: variable, converter: converter)
            }

            let clauses = item.decl.as(IfConfigDeclSyntax.self)?.clauses ?? []

            return clauses.flatMap { clause -> [StateMember] in
                guard case let .decls(decls) = clause.elements else {
                    return []
                }

                return members(in: decls)
            }
        }
    }

    func checkState(
        _ member: StateMember,
        owner: String?
    ) {
        if let message = stateMessage(for: member, owner: owner) {
            report(message, member: member)
        }

        let isOpen = StateTypes.openFrames.contains(member.name)

        if member.isVar, member.isPublic, !isOpen, !member.limitsSetter {
            report(StateMessage.writable, member: member)
        }
    }

    func checkFunctions(
        in block: MemberBlockSyntax,
        isPrivate: Bool
    ) {
        guard !isPrivate else {
            return
        }

        for item in block.members {
            if let function = item.decl.as(FunctionDeclSyntax.self), !function.modifiers.isPrivate {
                report(StateMessage.function, name: function.name.text, at: function.funcKeyword)
            }

            if let variable = item.decl.as(VariableDeclSyntax.self), !variable.modifiers.isPrivate,
               variable.hasSetter {
                let name = variable.bindings.first?.pattern.trimmedDescription ?? ""
                report(StateMessage.function, name: name, at: variable.bindingSpecifier)
            }
        }
    }

    func checkInput(_ member: StateMember) {
        if let message = Self.inputMessage(for: member) {
            report(message, member: member)
        }
    }

    func report(
        _ message: String,
        member: StateMember
    ) {
        findings.append(CheckFinding(
            path: path,
            line: member.line,
            message: message,
            name: member.name
        ))
    }

    func report(
        _ message: String,
        name: String,
        at token: TokenSyntax
    ) {
        let line = token.startLocation(converter: converter).line
        findings.append(CheckFinding(path: path, line: line, message: message, name: name))
    }

    func stateMessage(
        for member: StateMember,
        owner: String?
    ) -> String? {
        let names = member.typeNames

        if member.name == "errorNotice" || !names.isDisjoint(with: StateTypes.notices) {
            return StateMessage.notice
        }

        if names.contains("Shown") {
            return StateMessage.shown
        }

        let isModel = names.contains { $0.hasSuffix("Model") }

        if !names.isDisjoint(with: StateTypes.submodels) || isModel {
            return StateMessage.submodel
        }

        if member.isBare {
            return StateMessage.bare
        }

        return isAllowed(member, owner: owner) ? nil : StateMessage.unknown
    }

    func isAllowed(
        _ member: StateMember,
        owner: String?
    ) -> Bool {
        guard let name = member.mainTypeName else {
            return false
        }

        if let frames = StateTypes.frames[member.name] {
            return frames.contains(name)
        }

        let qualified = (member.mainTypeOwner ?? owner).map { "\($0).\(name)" } ?? name

        return behaviors.contains(qualified) || StateTypes.sharedBehaviors.contains(name)
    }
}

private extension DeclModifierListSyntax {
    var isPrivate: Bool {
        contains { ["private", "fileprivate"].contains($0.name.text) }
    }
}

private extension VariableDeclSyntax {
    var hasSetter: Bool {
        bindings.contains { binding in
            guard case let .accessors(accessors) = binding.accessorBlock?.accessors else {
                return false
            }

            return accessors.contains { $0.accessorSpecifier.text == "set" }
        }
    }
}

private extension String {
    var isNeedsName: Bool {
        hasPrefix("needs") && dropFirst("needs".count).first?.isUppercase == true
    }
}
