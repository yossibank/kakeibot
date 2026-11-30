#!/usr/bin/env python3
import os
import re
import sys

PACKAGES = os.path.join("ios", "Packages")
FAIL_LIMIT = 400
NOTICE_LIMIT = 300
VALUE_TYPE_LIMIT = 80
MODEL_FRAMES = {"State", "Input", "Output"}
STATE_PARTS = {"Fields", "Presented"}
FIXED_ROLES = {"DesignSystem": {"Values"}, "Features": {"Values"}}
KEPT_OWNERS = {"AppDatabase"}
SERIAL = re.compile(r"^V\d+(?:_\d+)*$")
OLD_OUTPUT = re.compile(r"^\w+ModelOutput\+")
MODEL_FILE = re.compile(r"^(?P<model>\w+(?:Model|Flow))\+(?P<role>\w+)$")
MEMBER = re.compile(r"^\s{4}(?:@\w+\s+)*(?:(?:public|internal|private|fileprivate|static|nonisolated)\s+)*(?:func|var|let)\s")
CONDITION = re.compile(r"^#if\b")
IMPORT = re.compile(r"^(?:@\w+\s+)*import\s")
EXTENSION = re.compile(
    r"^(?:@\w+(?:\([^)]*\))?\s+)*(?:(?:public|package|internal|fileprivate|private)\s+)?extension\s+"
    r"(?P<target>\[[^\]]*\]|[\w.]+)"
)
NESTED = re.compile(r"^\s{4}(?:@\w+(?:\([^)]*\))?\s+)*(?:(?:public|package|internal|fileprivate|private)\s+)?"
                    r"(?:(?:final|indirect)\s+)*(?:struct|class|enum|actor)\s+(?P<name>\w+)")


def count(path):
    with open(path, encoding="utf-8") as file:
        text = file.read()

    lines = text.split("\n")
    return len(lines) - 1 if lines and not lines[-1] else len(lines)


def targets(path):
    """ファイルが拡張する型を、入れ子の段ごとに分けて返す。"""
    found = []

    with open(path, encoding="utf-8") as file:
        for line in file:
            if match := EXTENSION.match(line):
                target = match.group("target")
                found.append(("Array",) if target.startswith("[") else tuple(target.split(".")))

    return found


def owners(path):
    """ファイルが拡張する型と、その親の名前を、入れ子の . を抜いた形で返す。"""
    return {"".join(parts[: index + 1]) for parts in targets(path) for index in range(len(parts))}


def base_of(path, owner, folder, bases):
    """同じフォルダから、拡張する型の本体のファイルを返す。入れ子の型は、親のファイルを返す。"""
    if base := bases.get((folder, f"{owner}.swift")):
        return base

    for parts in targets(path):
        if len(parts) > 1 and "".join(parts) == owner:
            return bases.get((folder, f"{parts[0]}.swift"))

    return None


def conditional(path):
    """import の後の中身が #if で包まれているか。DEBUG だけのファイルは戻せると見ない。"""
    with open(path, encoding="utf-8") as file:
        for line in file:
            if line.strip() and not IMPORT.match(line):
                return bool(CONDITION.match(line))

    return False


def acts_on(path, model):
    """モデルの本体に関数か値を足しているか。出す値だけの話題は +Output に戻す。"""
    current = False

    with open(path, encoding="utf-8") as file:
        for line in file:
            if match := EXTENSION.match(line):
                current = match.group("target") == model
            elif current and MEMBER.match(line):
                return True

    return False


def nested_types(path):
    with open(path, encoding="utf-8") as file:
        return [match.group("name") for line in file if (match := NESTED.match(line))]


def swift_files(root):
    for directory, folders, files in os.walk(os.path.join(root, PACKAGES)):
        folders[:] = sorted(folder for folder in folders if not folder.startswith("."))

        for name in sorted(files):
            if name.endswith(".swift") and name != "Package.swift":
                yield os.path.join(directory, name)


def module_of(relative):
    parts = relative.split(os.sep)
    return parts[parts.index("Sources") + 1] if "Sources" in parts[:-1] else None


def merge_notice(path, base, sizes, message):
    if base in sizes and sizes[path] + sizes[base] <= NOTICE_LIMIT:
        return f"{message}（足すと {sizes[path] + sizes[base]} 行）"

    return None


def model_notice(path, model, role, sizes):
    """画面のモデルの + のファイルのうち、本体か +State に戻せる物を見る。"""
    folder = os.path.dirname(path)
    body = os.path.join(folder, f"{model}.swift")
    state = os.path.join(folder, f"{model}+State.swift")

    if role in MODEL_FRAMES:
        return None

    if role in STATE_PARTS:
        return merge_notice(path, state, sizes, f"{model}+State に戻せる")

    if nested_types(path) == [role]:
        if sizes[path] > VALUE_TYPE_LIMIT:
            return None

        target = state if state in sizes else body
        name = os.path.splitext(os.path.basename(target))[0]
        return merge_notice(path, target, sizes, f"{VALUE_TYPE_LIMIT} 行までの値の型は {name} に戻せる")

    if not acts_on(path, model) and os.path.join(folder, f"{model}+Output.swift") in sizes:
        return merge_notice(path, os.path.join(folder, f"{model}+Output.swift"), sizes, f"話題のファイルは {model}+Output に戻せる")

    return merge_notice(path, body, sizes, f"話題のファイルは {model} に戻せる")


def check(root):
    errors = []
    notices = []
    files = list(swift_files(root))
    sizes = {path: count(path) for path in files}
    bases = {}

    for path in files:
        bases.setdefault((os.path.dirname(path), os.path.basename(path)), path)

    for path in files:
        relative = os.path.relpath(path, root)
        name = os.path.splitext(os.path.basename(path))[0]
        module = module_of(relative)

        if sizes[path] > FAIL_LIMIT:
            errors.append(f"{relative}:1: error: 1 つのファイルは {FAIL_LIMIT} 行までにする（今は {sizes[path]} 行）")
        elif sizes[path] > NOTICE_LIMIT and module:
            notices.append(f"{relative}:1: notice: {NOTICE_LIMIT} 行を超えた（{sizes[path]} 行）。分けるか、小さくできないかを見る")

        if "+" not in name:
            continue

        owner, _, role = name.partition("+")

        if owner not in owners(path):
            errors.append(f"{relative}:1: error: {name} に extension {owner} が無い。ファイルの頭は拡張する型の名前にする")

        if module == "FeatureModels" and OLD_OUTPUT.match(name):
            errors.append(f"{relative}:1: error: <型>ModelOutput+<話題> は使わない。話題の操作と出す値を <型>Model+<話題> にまとめる")

        if not module or owner in KEPT_OWNERS or SERIAL.match(role) or role in FIXED_ROLES.get(module, set()) or conditional(path):
            continue

        if model := MODEL_FILE.match(name):
            message = model_notice(path, model.group("model"), role, sizes)
        else:
            base = base_of(path, owner, os.path.dirname(path), bases)
            base_name = os.path.splitext(os.path.basename(base))[0] if base else ""
            message = merge_notice(path, base, sizes, f"{base_name} のファイルに戻せる") if base else None

        if message:
            notices.append(f"{relative}:1: notice: {message}")

    return errors, notices


def main():
    root = sys.argv[sys.argv.index("--root") + 1] if "--root" in sys.argv else None
    root = root or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    errors, notices = check(root)
    report = "--report" in sys.argv
    lines = errors + (notices if report else [])

    if lines:
        print("\n".join(lines))

    if report:
        print(f"{len(errors)} 件の誤り、{len(notices)} 件の知らせ")

    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
