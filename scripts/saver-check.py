#!/usr/bin/env python3
import os
import re
import sys

MODELS = os.path.join("android", "featuremodels", "src", "main")
SCREENS = os.path.join("android", "app", "src", "main")
MODEL = re.compile(r"^(?:(?:public|internal)\s+)?class\s+(?P<name>\w+Model)(?:State)?\b")
FIELDS = re.compile(r"^\s*(?:(?:public|internal)\s+)?var\s+fields\s*:")
MAKER = re.compile(r"\b(?P<maker>remember\w*|Saver)\s*[({<]")
STRING = re.compile(r'"(?:\\.|[^"\\])*"')
SAVED = {"rememberSaveable", "Saver"}
LOOKBACK = 12
LEFT = {
    "RecordsModel": "選んだ日だけを持ち、タブを開き直すと今日に戻してよい",
    "RecurringListModel": "並べ替えの途中だけを持ち、指を離すと消える",
}


def code(line):
    return STRING.sub('""', line).split("//")[0]


def kotlin_files(root, folder):
    for directory, _, files in sorted(os.walk(os.path.join(root, folder))):
        for name in sorted(files):
            if name.endswith(".kt"):
                yield os.path.join(directory, name)


def read(path):
    with open(path, encoding="utf-8") as file:
        return [code(line) for line in file.read().split("\n")]


def holding(root):
    names = set()

    for path in kotlin_files(root, MODELS):
        lines = read(path)
        models = [found.group("name") for found in map(MODEL.match, lines) if found]

        if models and any(FIELDS.match(line) for line in lines):
            names.add(models[0])

    return names - set(LEFT)


def maker(lines, index, call):
    for line_index in range(index, max(index - LOOKBACK, -1), -1):
        text = lines[line_index] if line_index != index else lines[index][:call]
        found = list(MAKER.finditer(text))

        if found:
            return found[-1].group("maker")

    return None


def main():
    root = sys.argv[sys.argv.index("--root") + 1] if "--root" in sys.argv else None
    root = root or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    models = holding(root)

    errors = [
        f"{folder}:1: error: 見るフォルダに Kotlin のファイルが無い（フォルダの定数を直す）"
        for folder in (MODELS, SCREENS)
        if next(kotlin_files(root, folder), None) is None
    ]

    if models:
        call = re.compile(r"(?<![\w.])(?P<name>" + "|".join(sorted(models)) + r")\(")

        for path in kotlin_files(root, SCREENS):
            lines = read(path)

            for index, line in enumerate(lines):
                if line.lstrip().startswith("import "):
                    continue

                for found in call.finditer(line):
                    made = maker(lines, index, found.start())

                    if made not in SAVED:
                        relative = os.path.relpath(path, root)
                        message = "入力を持つモデルは rememberSaveable と Saver で作る"
                        errors.append(f"{relative}:{index + 1}: error: {message}: {found.group('name')}")

    print("\n".join(errors))
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
