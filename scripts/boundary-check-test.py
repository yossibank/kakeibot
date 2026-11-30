#!/usr/bin/env python3
import os
import subprocess
import sys
import tempfile

CHECK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "boundary-check.py")
SOURCES = os.path.join("ios", "Packages", "KakeibotApp", "Sources")
VIEW = os.path.join(SOURCES, "Features", "Screens", "EntryView.swift")
APP_VIEW = os.path.join(SOURCES, "AppFeature", "Main", "MainView.swift")
MODEL = os.path.join(SOURCES, "FeatureModels", "Screens", "EntryModel.swift")
VIEW_SOURCE = """
struct EntryView: View {
    let model: EntryModel

    var body: some View {
        Text(model.state.fields.memo.trimmed)
            .onTapGesture {
                model.state.presented.sheet.show(.offer(.share))
            }
        Text("model.state.a.b.c.d")
        // model.state.a.b.c.d
//VIEW
    }
}
"""
MODEL_SOURCE = """
final class EntryModel {
    let runtime = Runtime()

    func listen() {
        runtime.listening = Task { [weak self] in
            await self?.read()
        }
    }

    func export() async -> Data {
        await Task.detached {
            Data()
        }.value
    }

    @discardableResult
    func save(
        _ draft: Draft
    ) -> Task<Void, Never> {
        Task {
            await store(draft)
        }
    }

    func wait() async throws {
        try await Task.sleep(for: .seconds(1))
        guard !Task.isCancelled else {
            return
        }
    }
//MODEL
}
"""
VIEW_CASES = [
    ("5 段の読み", "        Text(model.state.submodels.icon.state.fields.color)", "state.submodels.icon.state.fields.color"),
    ("4 段の読み", "        Text(model.state.payment.date.weekday.shortName)", "state.payment.date.weekday.shortName"),
    ("Optional の 4 段", "        Text(model.state.presented.overlay.current?.sheet)", "state.presented.overlay.current.sheet"),
    ("呼び出しを挟む 4 段", "        Text(model.state.items.list.indices.contains(index))", "state.items.list.indices.contains"),
    ("引数の中の 4 段", "        model.open(model.state.payment.date.weekday.name)", "state.payment.date.weekday.name"),
    ("4 段の書き込み", "        model.state.fields.schedule.isOpen.toggle()", "state.fields.schedule.isOpen.toggle"),
    ("行をまたぐ 4 段", "        model.state.notices\n            .cleared.current\n            .map { $0 }", "state.notices.cleared.current.map"),
]
MODEL_CASES = [
    ("持ち主の無い Task", "    func refreshLater() {\n        Task {\n            await refresh()\n        }\n    }", "runtime に持つ"),
    ("持ち主の無い Task.detached", "    func run() {\n        Task.detached {\n            work()\n        }\n    }", "runtime に持つ"),
    ("MainActor の Task", "    func hop() {\n        Task { @MainActor in\n            update()\n        }\n    }", "runtime に持つ"),
]


def write(root, relative, text):
    path = os.path.join(root, relative)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as file:
        file.write(text)


def run(view="", model="", app=False):
    with tempfile.TemporaryDirectory() as root:
        write(root, VIEW, VIEW_SOURCE.replace("//VIEW", "" if app else view))
        write(root, APP_VIEW, VIEW_SOURCE.replace("//VIEW", view if app else ""))
        write(root, MODEL, MODEL_SOURCE.replace("//MODEL", model))
        command = [sys.executable, "-I", CHECK, "--root", root]
        return subprocess.run(command, capture_output=True, text=True, check=False)


def main():
    failures = []
    result = run()

    if result.returncode != 0 or result.stdout.strip():
        failures.append(f"error: 正しい画面とモデル: 出力が違う\n{result.stdout}{result.stderr}")

    cases = [(name, {"view": member}, expected) for name, member, expected in VIEW_CASES]
    cases += [(name, {"model": member}, expected) for name, member, expected in MODEL_CASES]
    cases += [(f"アプリの {name}", {"view": member, "app": True}, expected) for name, member, expected in VIEW_CASES[:1]]

    for name, members, expected in cases:
        result = run(**members)

        if result.returncode == 0 or expected not in result.stdout or len(result.stdout.strip().split("\n")) != 1:
            failures.append(f"error: {name}: 出力が違う\n{result.stdout}{result.stderr}")

    print("\n".join(failures))
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
