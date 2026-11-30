#!/usr/bin/env python3
import os
import subprocess
import sys
import tempfile

CHECK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "saver-check.py")
MODELS = os.path.join("android", "featuremodels", "src", "main", "kotlin")
SCREENS = os.path.join("android", "app", "src", "main", "kotlin")
MODEL_SOURCES = {
    "EntryModel.kt": """
class EntryModel(
    parts: ScreenParts,
    saved: String? = null,
)
""",
    "EntryModelState.kt": """
class EntryModelState {
    var fields: Fields by mutableStateOf(Fields())
        private set
}
""",
    "TotalModel.kt": """
class TotalModel(
    parts: ScreenParts,
) {
    class State {
        var total: Int by mutableStateOf(0)
            private set
    }
}
""",
    "RecordsModel.kt": """
class RecordsModel(
    parts: ScreenParts,
) {
    class State {
        var fields: Fields by mutableStateOf(Fields())
            private set
    }
}
""",
}
SAVED_SOURCE = """
@Composable
internal fun rememberEntryModel(parts: ScreenParts): EntryModel {
    val saver = Saver<EntryModel, String>(
        save = { it.saved() },
        restore = { EntryModel(parts = parts, saved = it) },
    )

    return rememberSaveable(parts, saver = saver) {
        EntryModel(parts = parts)
    }
}

@Composable
fun TotalView(parts: ScreenParts) {
    val total = remember(parts) { TotalModel(parts) }
    val records = remember(parts) { RecordsModel(parts) }
    val entry = rememberEntryModel(parts)
    val notice = "EntryModel(parts)"
}
"""
CASES = [
    (
        "remember の 1 行",
        "    val model = remember(parts) { EntryModel(parts) }",
        "EntrySheet.kt:3: error: 入力を持つモデルは rememberSaveable と Saver で作る: EntryModel",
    ),
    (
        "remember の中の行",
        "    val model = remember(parts) {\n        EntryModel(\n            parts = parts,\n        )\n    }",
        "EntrySheet.kt:4: error: 入力を持つモデルは rememberSaveable と Saver で作る: EntryModel",
    ),
    (
        "remember の外",
        "    val model = EntryModel(parts)",
        "EntrySheet.kt:3: error: 入力を持つモデルは rememberSaveable と Saver で作る: EntryModel",
    ),
]


def write(root, relative, text):
    path = os.path.join(root, relative)
    os.makedirs(os.path.dirname(path), exist_ok=True)

    with open(path, "w", encoding="utf-8") as file:
        file.write(text)


def run(screen=None):
    with tempfile.TemporaryDirectory() as root:
        for name, text in MODEL_SOURCES.items():
            write(root, os.path.join(MODELS, name), text)

        write(root, os.path.join(SCREENS, "EntryModelSaver.kt"), SAVED_SOURCE)

        if screen is not None:
            write(root, os.path.join(SCREENS, "EntrySheet.kt"), f"@Composable\nfun EntrySheet() {{\n{screen}\n}}\n")

        command = [sys.executable, "-I", CHECK, "--root", root]
        return subprocess.run(command, capture_output=True, text=True, check=False)


def main():
    failures = []
    result = run()

    if result.returncode != 0 or result.stdout.strip():
        failures.append(f"error: 正しい作り方: 出力が違う\n{result.stdout}{result.stderr}")

    for name, screen, expected in CASES:
        result = run(screen)

        if result.returncode == 0 or expected not in result.stdout or len(result.stdout.strip().split("\n")) != 1:
            failures.append(f"error: {name}: 出力が違う\n{result.stdout}{result.stderr}")

    print("\n".join(failures))
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
