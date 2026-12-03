import Testing

struct BoundaryCase: Sendable, CustomTestStringConvertible {
    let name: String
    let member: String
    let chain: String
}

extension BoundaryCase {
    static let view = [
        BoundaryCase(
            name: "5 段の読み",
            member: "        Text(model.state.submodels.icon.state.fields.color)",
            chain: "state.submodels.icon.state.fields.color"
        ),
        BoundaryCase(
            name: "4 段の読み",
            member: "        Text(model.state.payment.date.weekday.shortName)",
            chain: "state.payment.date.weekday.shortName"
        ),
        BoundaryCase(
            name: "Optional の 4 段",
            member: "        Text(model.state.presented.overlay.current?.sheet)",
            chain: "state.presented.overlay.current.sheet"
        ),
        BoundaryCase(
            name: "呼び出しを挟む 4 段",
            member: "        Text(model.state.items.list.indices.contains(index))",
            chain: "state.items.list.indices.contains"
        ),
        BoundaryCase(
            name: "引数の中の 4 段",
            member: "        model.open(model.state.payment.date.weekday.name)",
            chain: "state.payment.date.weekday.name"
        ),
        BoundaryCase(
            name: "4 段の書き込み",
            member: "        model.state.fields.schedule.isOpen.toggle()",
            chain: "state.fields.schedule.isOpen.toggle"
        ),
        BoundaryCase(
            name: "行をまたぐ 4 段",
            member: "        model.state.notices\n            .cleared.current\n            .map { $0 }",
            chain: "state.notices.cleared.current.map"
        ),
        BoundaryCase(
            name: "添え字を挟む 4 段",
            member: "        Text(model.state.items.list[0].name.text)",
            chain: "state.items.list.name.text"
        ),
        BoundaryCase(
            name: "文字列に埋めた 4 段",
            member: "        Text(\"\\(model.state.payment.date.weekday.name)\")",
            chain: "state.payment.date.weekday.name"
        )
    ]

    static let model = [
        BoundaryCase(
            name: "持ち主の無い Task",
            member: "    func refreshLater() {\n        Task {\n            await refresh()\n        }\n    }",
            chain: "Task"
        ),
        BoundaryCase(
            name: "持ち主の無い Task.detached",
            member: "    func run() {\n        Task.detached {\n            work()\n        }\n    }",
            chain: "Task.detached"
        ),
        BoundaryCase(
            name: "MainActor の Task",
            member: "    func hop() {\n        Task { @MainActor in\n            update()\n        }\n    }",
            chain: "Task"
        ),
        BoundaryCase(
            name: "型引数を書いた Task",
            member: "    func hop() {\n        Task<Void, Never> {\n            update()\n        }\n    }",
            chain: "Task"
        ),
        BoundaryCase(
            name: "runtime でない所に持つ Task",
            member: "    func hop() {\n        state.task = Task {\n            update()\n        }\n    }",
            chain: "Task"
        )
    ]

    var testDescription: String {
        name
    }
}
