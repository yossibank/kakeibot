#!/usr/bin/env python3
import os
import re
import sys

PACKAGES = os.path.join("ios", "Packages")
ANDROID = "android"
APP_SCREENS = os.path.join("android", "app", "src", "main")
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
KOTLIN_FRAMES = {"State", "Input", "Output", "Fields", "Presented"}
KOTLIN_STATE_PARTS = {"Fields", "Presented"}
KOTLIN_OLD_OUTPUT = re.compile(r"^\w+(?:Model|Flow)Output[A-Z]\w*$")
KOTLIN_OWNER = re.compile(r"(?:Model|Flow)(?=[A-Z])")
KOTLIN_VIEW = re.compile(r"^(?P<screen>\w+?(?:View|Sheet))(?P<section>[A-Z]\w*)$")
KOTLIN_NESTED_FRAME = re.compile(r"^    (?:(?:public|internal|private|data|final|open)\s+)*class\s+(?P<frame>State|Input|Output)\b", re.M)
KOTLIN_MODIFIERS = r"^(?:(?:public|internal|private|data|final|open|sealed|abstract|enum|value|inline|@\w+)\s+)*"
MODEL_FOLDER = "Model"
TOPIC_FOLDER = "Topics"
DIGITS = re.compile(r"\d+")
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


def is_topic(path, name):
    """モデルの + のファイルのうち、枠でも値の型でもない物か。"""
    match = MODEL_FILE.match(name)

    if not match or match.group("role") in MODEL_FRAMES | STATE_PARTS:
        return False

    return nested_types(path) != [match.group("role")]


def topic_error(path, name):
    """話題のファイルが Topics/ に、ほかのファイルが Topics/ の外にあるかを見る。"""
    folder = os.path.basename(os.path.dirname(path))

    if folder == MODEL_FOLDER and is_topic(path, name):
        return f"モデルの話題のファイルは、{MODEL_FOLDER}/ の隣の {TOPIC_FOLDER}/ に置く"

    if folder == TOPIC_FOLDER and not is_topic(path, name):
        return f"{TOPIC_FOLDER}/ には、モデルの話題のファイル（<型>Model+<話題>）だけを置く"

    return None


def mixed_folders(paths):
    """ファイルと子フォルダの両方を持つフォルダを返す。"""
    holders = {os.path.dirname(path) for path in paths}
    parents = set()

    for holder in holders:
        parent = os.path.dirname(holder)

        while parent and parent not in parents:
            parents.add(parent)
            parent = os.path.dirname(parent)

    return sorted(holders & parents)


def uneven_digits(paths):
    """数字のほかが同じ名前のうち、数字の桁がそろっていないファイルを返す。"""
    groups = {}

    for path in paths:
        name = os.path.basename(path)
        key = (os.path.dirname(path), DIGITS.sub("#", name))
        groups.setdefault(key, []).append((tuple(len(run) for run in DIGITS.findall(name)), path))

    found = []

    for members in groups.values():
        widest = max(lengths for lengths, _ in members)
        found += [path for lengths, path in members if lengths != widest]

    return sorted(found)


def layout_errors(root, paths, kind):
    errors = []

    for folder in mixed_folders(paths):
        relative = os.path.relpath(folder, root)
        errors.append(f"{relative}:1: error: 1 つのフォルダには、{kind} のファイルか子フォルダのどちらかだけを置く")

    for path in uneven_digits(paths):
        relative = os.path.relpath(path, root)
        errors.append(f"{relative}:1: error: ファイルの名前の数字は、桁をそろえる（V1_01_0 のように 0 で埋める）")

    return errors


def model_notice(path, model, role, sizes):
    """画面のモデルの + のファイルのうち、本体か +State に戻せる物を見る。"""
    folder = os.path.dirname(path)

    if os.path.basename(folder) == TOPIC_FOLDER:
        folder = os.path.join(os.path.dirname(folder), MODEL_FOLDER)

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
    errors, notices = check_swift(root)
    kotlin_errors, kotlin_notices = check_kotlin(root)
    return errors + kotlin_errors, notices + kotlin_notices


def check_swift(root):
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

        if message := topic_error(path, name):
            errors.append(f"{relative}:1: error: {message}")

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

    sources = [path for path in files if module_of(os.path.relpath(path, root))]
    errors += layout_errors(root, sources, "Swift")

    return errors, notices


def kotlin_files(root):
    for directory, folders, files in os.walk(os.path.join(root, ANDROID)):
        folders[:] = sorted(folder for folder in folders if not folder.startswith(".") and folder != "build")

        for name in sorted(files):
            if name.endswith(".kt"):
                yield os.path.join(directory, name)


def is_test(relative):
    parts = relative.split(os.sep)

    if "src" not in parts[:-1]:
        return True

    source_set = parts[parts.index("src") + 1]
    return source_set.startswith("test") or source_set.endswith("Test")


def declares(path, name, kinds="class"):
    pattern = re.compile(KOTLIN_MODIFIERS + rf"(?:{kinds})\s+{name}\b", re.M)

    with open(path, encoding="utf-8") as file:
        return bool(pattern.search(file.read()))


def nested_frame(path):
    with open(path, encoding="utf-8") as file:
        match = KOTLIN_NESTED_FRAME.search(file.read())

    return match.group("frame") if match else None


def kotlin_owner(path, name, sizes):
    """名前を、同じフォルダに本体のある <型>Model か <型>Flow と、残りの役割に分ける。"""
    folder = os.path.dirname(path)

    for match in KOTLIN_OWNER.finditer(name):
        model = name[: match.end()]
        framed = any(os.path.join(folder, f"{model}{frame}.kt") in sizes for frame in ("State", "Input", "Output"))

        if os.path.join(folder, f"{model}.kt") in sizes and (model.endswith("Model") or framed):
            return model, name[match.end():]

    return None, None


def acts_on_kotlin(path, model):
    """モデルの本体に関数を足しているか。出す値だけの話題は <型>ModelOutput に戻す。"""
    pattern = re.compile(r"^(?:(?:public|internal|private|suspend|inline)\s+)*fun\s+(?:<[^>]*>\s+)?" + model + r"\.", re.M)

    with open(path, encoding="utf-8") as file:
        return bool(pattern.search(file.read()))


def kotlin_model_notice(path, model, role, sizes):
    """画面のモデルの分けたファイルのうち、本体か枠に戻せる物を見る。"""
    folder = os.path.dirname(path)
    body = os.path.join(folder, f"{model}.kt")
    state = os.path.join(folder, f"{model}State.kt")
    output = os.path.join(folder, f"{model}Output.kt")
    name = model + role

    if role in KOTLIN_STATE_PARTS:
        return merge_notice(path, state, sizes, f"{model}State に戻せる")

    if role in KOTLIN_FRAMES:
        return None

    if declares(path, name, "class|interface|object"):
        if sizes[path] > VALUE_TYPE_LIMIT:
            return None

        target = state if state in sizes else body
        target_name = os.path.splitext(os.path.basename(target))[0]
        return merge_notice(path, target, sizes, f"{VALUE_TYPE_LIMIT} 行までの値の型は {target_name} に戻せる")

    if not acts_on_kotlin(path, model) and output in sizes:
        return merge_notice(path, output, sizes, f"話題のファイルは {model}Output に戻せる")

    return merge_notice(path, body, sizes, f"話題のファイルは {model} に戻せる")


def kotlin_view_notice(path, relative, name, sizes):
    """画面の区切りのファイルのうち、本体の画面に戻せる物を見る。"""
    if not relative.startswith(APP_SCREENS + os.sep) or not (match := KOTLIN_VIEW.match(name)):
        return None

    screen = match.group("screen")
    base = os.path.join(os.path.dirname(path), f"{screen}.kt")
    return merge_notice(path, base, sizes, f"{screen} のファイルに戻せる") if base in sizes else None


def check_kotlin(root):
    errors = []
    notices = []
    files = list(kotlin_files(root))
    sizes = {path: count(path) for path in files}

    for path in files:
        relative = os.path.relpath(path, root)
        name = os.path.splitext(os.path.basename(path))[0]
        test = is_test(relative)

        if sizes[path] > FAIL_LIMIT:
            errors.append(f"{relative}:1: error: 1 つのファイルは {FAIL_LIMIT} 行までにする（今は {sizes[path]} 行）")
        elif sizes[path] > NOTICE_LIMIT and not test:
            notices.append(f"{relative}:1: notice: {NOTICE_LIMIT} 行を超えた（{sizes[path]} 行）。分けるか、小さくできないかを見る")

        if test:
            continue

        if name.endswith("Model") and (nested := nested_frame(path)):
            errors.append(f"{relative}:1: error: {name} の中に {nested} を置かない。{name}{nested}.kt の {name}{nested} に分ける")

        if KOTLIN_OLD_OUTPUT.match(name):
            errors.append(f"{relative}:1: error: <型>ModelOutput<話題>.kt は使わない。話題の操作と出す値を <型>Model<話題>.kt にまとめる")

        model, role = kotlin_owner(path, name, sizes)

        if model and role in KOTLIN_FRAMES and not declares(path, name):
            errors.append(f"{relative}:1: error: {name}.kt に class {name} が無い。枠のファイルは同じ名前の型を置く")

        if model:
            message = kotlin_model_notice(path, model, role, sizes)
        else:
            message = kotlin_view_notice(path, relative, name, sizes)

        if message:
            notices.append(f"{relative}:1: notice: {message}")

    sources = [path for path in files if not is_test(os.path.relpath(path, root))]
    errors += layout_errors(root, sources, "Kotlin")

    return errors, notices


def main():
    root = sys.argv[sys.argv.index("--root") + 1] if "--root" in sys.argv else None
    root = root or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    errors, notices = check(root)

    for folder, files in ((PACKAGES, swift_files(root)), (ANDROID, kotlin_files(root))):
        if next(files, None) is None:
            errors.append(f"{folder}:1: error: 見るフォルダにファイルが無い（フォルダの定数を直す）")
    report = "--report" in sys.argv
    lines = errors + (notices if report else [])

    if lines:
        print("\n".join(lines))

    if report:
        print(f"{len(errors)} 件の誤り、{len(notices)} 件の知らせ")

    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
