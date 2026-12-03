#!/usr/bin/env python3
import os
import re
import sys

SOURCES = os.path.join("ios", "Packages", "KakeibotApp", "Sources")
VIEW_FOLDERS = [os.path.join(SOURCES, "Features"), os.path.join(SOURCES, "AppFeature")]
MODEL_FOLDER = os.path.join(SOURCES, "FeatureModels")
CHAIN_LIMIT = 4
TASK_ALLOWED = {
    os.path.join(MODEL_FOLDER, "Shared", "Model", "ObservationRound.swift"): 1,
    os.path.join(MODEL_FOLDER, "Screens", "Entry", "Voice", "EntryVoiceListener.swift"): 1,
}
STRING = re.compile(r'"(?:\\.|[^"\\])*"')
PARENS = re.compile(r"\([^()]*\)")
ARGUMENTS = r"\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)"
CHAIN = re.compile(r"(?<=[\w)\]])\.state((?:\s*[?!]?\.\s*\w+(?:" + ARGUMENTS + r")?)+)")
SEGMENT = re.compile(r"\.\s*(\w+)")
TASK = re.compile(r"(?<![\w.])Task(?:\.detached)?\s*[{(]")
RUNTIME = re.compile(r"\bruntime\.\w+\s*=\s*Task\b")
AWAITED = re.compile(r"\bawait\s+Task\.detached\b")
FUNC = re.compile(r"^\s*(?:@\w+(?:\([^)]*\))?\s+)*(?:(?:public|internal|private|fileprivate|static|nonisolated|mutating)\s+)*func\s")
RETURNS_TASK = re.compile(r"->\s*Task<")


def code(line):
    return STRING.sub('""', line).split("//")[0]


def collapse(text):
    while True:
        folded = PARENS.sub("", text)

        if folded == text:
            return text

        text = folded


def logical_lines(lines):
    index = 0

    while index < len(lines):
        text = code(lines[index])
        start = index

        while index + 1 < len(lines) and code(lines[index + 1]).lstrip().startswith("."):
            index += 1
            text += code(lines[index]).strip()

        yield start, text
        index += 1


def deep_chains(text):
    for match in CHAIN.finditer(text):
        chain = match.group(1)
        segments = SEGMENT.findall(collapse(chain))

        if len(segments) >= CHAIN_LIMIT:
            yield "state." + ".".join(segments)

        for arguments in re.findall(ARGUMENTS, chain):
            yield from deep_chains(arguments[1:-1])


def check_chains(path, relative, errors):
    with open(path, encoding="utf-8") as file:
        lines = file.read().split("\n")

    for index, text in logical_lines(lines):
        for chain in deep_chains(text):
            errors.append(
                f"{relative}:{index + 1}: error: 画面は state の先を {CHAIN_LIMIT - 1} 段より深く読み書きしない"
                f"（モデルの関数か output に置く）: {chain}"
            )
            break


def returns_task(lines, index):
    for start in range(index, -1, -1):
        if FUNC.match(lines[start]):
            signature = ""

            for line in lines[start:index + 1]:
                signature += code(line)

                if "{" in code(line):
                    break

            return bool(RETURNS_TASK.search(signature))

    return False


def check_tasks(path, relative, errors):
    with open(path, encoding="utf-8") as file:
        lines = file.read().split("\n")

    allowed = TASK_ALLOWED.get(relative, 0)

    for index, line in enumerate(lines):
        text = code(line)

        if not TASK.search(text) or RUNTIME.search(text) or AWAITED.search(text):
            continue

        if returns_task(lines, index):
            continue

        if allowed > 0:
            allowed -= 1
            continue

        errors.append(
            f"{relative}:{index + 1}: error: モデルの Task は runtime に持つ"
            "（runtime.x = Task、その場で await、Task を返す関数のどれか）"
        )


def swift_files(root, folder):
    for directory, _, files in sorted(os.walk(os.path.join(root, folder))):
        for name in sorted(files):
            if name.endswith(".swift"):
                path = os.path.join(directory, name)
                yield path, os.path.relpath(path, root)


def main():
    root = sys.argv[sys.argv.index("--root") + 1] if "--root" in sys.argv else None
    root = root or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    errors = []

    for folder in VIEW_FOLDERS + [MODEL_FOLDER]:
        files = list(swift_files(root, folder))
        check = check_tasks if folder == MODEL_FOLDER else check_chains

        for path, relative in files:
            check(path, relative, errors)

        if not files:
            errors.append(f"{folder}:1: error: 見るフォルダに Swift のファイルが無い（フォルダの定数を直す）")

    print("\n".join(errors))
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
