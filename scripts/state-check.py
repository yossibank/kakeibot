#!/usr/bin/env python3
# Kotlin の State と Input を見る。Swift は ios/Tools/StateCheck が構文木で見る
import os
import re
import sys

FOLDERS = [
    os.path.join("android", "featuremodels", "src", "main"),
    os.path.join("android", "app", "src", "main", "kotlin", "com", "yossibank", "kakeibot", "appfeature"),
]
EXTENSION = ".kt"
PART = re.compile(r"^\s*(?:(?:public|internal|private|final)\s+)*class\s+(?:\w*(?:Model|Flow))?(?P<part>State|Input)\b")
DECLARATION = re.compile(
    r"^\s*(?P<modifiers>(?:@\w+(?:\([^)]*\))?\s+"
    r"|(?:public|internal|private|override|lateinit)\s+)*)"
    r"(?P<kind>var|val)\s+(?P<name>\w+)\s*(?::\s*(?P<type>[^={]+?))?\s*,?\s*(?P<rest>(?:=|by\b|\{).*)?$"
)
STRING = re.compile(r'"(?:\\.|[^"\\])*"')
WRAPPER = re.compile(r"^(?:List|MutableList|ImmutableList|PersistentList|Set)<(.*)>$")
BARE = {
    "Boolean", "Int", "Long", "Short", "Byte", "Double", "Float", "BigDecimal", "String", "Char",
    "LocalDate", "LocalDateTime", "Instant", "YearMonth", "UUID",
}
LITERAL = re.compile(r'^(?:true|false|-?\d[\d_]*(?:\.\d+)?[LlFf]?|"")$')
PRIMITIVE_STATE = re.compile(r"^mutable(?:Int|Long|Float|Double)StateOf\(")
STATE_OF = re.compile(r"^mutableStateOf\((.*)\)$")
NOTICE_TYPE = re.compile(r"\b(?:ErrorNotice|UndoNotice)\b")
INPUT_MARK = re.compile(r"needs[A-Z]\w*|is(?:Refreshing|Starting|Stopping|Running|Working|Saving|Sending|Requesting|Pending)")
INPUT_HANDLE = re.compile(r"(?:^|[^\w.])Job\b")
INPUT_HANDLE_VALUE = re.compile(r"^(?:\w+\.)*launch\b")
FLAG_VALUE = {"true", "false"}


def code(line):
    return STRING.sub('""', line).split("//")[0]


def depths(lines, start):
    braces = parens = 0
    opened = False

    for index in range(start, len(lines)):
        yield index, braces, parens
        text = code(lines[index])
        braces += text.count("{") - text.count("}")
        parens += text.count("(") - text.count(")")
        opened = opened or "{" in text

        if opened and braces <= 0:
            return


def bare(text):
    name = text.replace(" ", "")

    while True:
        unwrapped = name.rstrip("?")

        if match := WRAPPER.match(unwrapped):
            unwrapped = match.group(1)

        if unwrapped == name:
            break

        name = unwrapped

    return name in BARE


def initial(rest):
    if not rest:
        return None

    value = rest[1:].strip() if rest.startswith("=") else rest[2:].strip() if rest.startswith("by") else None

    if value is None:
        return None

    if match := STATE_OF.match(value):
        return match.group(1).strip()

    return value


def bare_initial(rest):
    value = initial(rest)

    if value is None:
        return False

    return bool(LITERAL.match(value) or PRIMITIVE_STATE.match(value))


def is_flag(declared, rest):
    if declared:
        return declared.rstrip("?") == "Boolean"
    return initial(rest) in FLAG_VALUE


def input_error(name, declared, rest):
    """Input の直下の値のうち、外から来る値でない物を見分けて文を返す。当たらない時は None を返す。"""
    if INPUT_HANDLE.search(declared) or INPUT_HANDLE_VALUE.match(initial(rest) or ""):
        return "動いている Task と Job は Input に置かない（モデルの Runtime へ）"

    if is_flag(declared, rest) and INPUT_MARK.fullmatch(name):
        return "実行中の印と、走らせ直すための印は Input に置かない（task の鍵か、State の値の型へ）"

    return None


def check(path, relative, errors):
    with open(path, encoding="utf-8") as file:
        lines = file.read().split("\n")

    for start, line in enumerate(lines):
        found = PART.match(code(line))

        if not found:
            continue

        part = found.group("part")

        rows = list(depths(lines, start))
        for position, (index, braces, parens) in enumerate(rows):
            member = (braces, parens) == (1, 0)
            constructor = (braces, parens) == (0, 1) and index != start

            if not (member or constructor):
                continue

            match = DECLARATION.match(code(lines[index]))

            if not match:
                continue

            end = position

            while end + 1 < len(rows) and rows[end + 1][1:] != (1, 0):
                end += 1

            following = lines[rows[end + 1][0]].strip() if end + 1 < len(rows) else ""

            if following.startswith("get("):
                continue

            name = match.group("name")
            kind = match.group("kind")
            declared = (match.group("type") or "").strip()
            rest = (match.group("rest") or "").strip()
            modifiers = match.group("modifiers").split()

            def report(message):
                errors.append(f"{relative}:{index + 1}: error: {message}: {name}")

            if part == "Input":
                if message := input_error(name, declared, rest):
                    report(message)

                continue

            if name == "errorNotice" or NOTICE_TYPE.search(declared) or NOTICE_TYPE.match(initial(rest) or ""):
                report("知らせは State の直下に置かず、notices に置く")
            elif bare(declared) if declared else bare_initial(rest):
                report("裸の値は State の直下に置かない（input・output・presented・fields・値の型へ）")

            if kind != "var" or "private" in modifiers:
                continue

            if not (member and following == "private set"):
                report("State の直下の var は、書けるのをモデルだけにする（private set）")


def main():
    root = sys.argv[sys.argv.index("--root") + 1] if "--root" in sys.argv else None
    root = root or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    errors = []

    for folder in FOLDERS:
        count = 0

        for directory, _, files in sorted(os.walk(os.path.join(root, folder))):
            for name in sorted(files):
                if name.endswith(EXTENSION):
                    path = os.path.join(directory, name)
                    check(path, os.path.relpath(path, root), errors)
                    count += 1

        if count == 0:
            errors.append(f"{folder}:1: error: 見るフォルダに Kotlin のファイルが無い（FOLDERS を直す）")

    print("\n".join(errors))
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
