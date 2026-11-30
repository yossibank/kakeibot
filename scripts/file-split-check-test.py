#!/usr/bin/env python3
import os
import subprocess
import sys
import tempfile

CHECK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "file-split-check.py")
APP = os.path.join("ios", "Packages", "KakeibotApp", "Sources")
KIT = os.path.join("ios", "Packages", "KakeibotKit", "Sources")
MODEL = os.path.join(APP, "FeatureModels", "Screens", "Entry")
VIEW = os.path.join(APP, "Features", "Screens", "Entry")
DESIGN = os.path.join(APP, "DesignSystem", "Components")
CORE = os.path.join(KIT, "Core", "Concepts", "Wallet")
STORE = os.path.join(KIT, "Store", "Writes", "Methods")
TESTS = os.path.join("ios", "Packages", "KakeibotKit", "Tests", "CoreTests")


def source(head, lines):
    return head + "\n" + "    let value = 0\n" * lines + "}\n"


BASE = {
    os.path.join(MODEL, "EntryModel.swift"): source("final class EntryModel {", 250),
    os.path.join(MODEL, "EntryModel+State.swift"): source("extension EntryModel {", 250),
    os.path.join(MODEL, "EntryModel+Input.swift"): source("extension EntryModel {", 10),
    os.path.join(MODEL, "EntryModel+Output.swift"): source("extension EntryModel.Output {", 10),
    os.path.join(MODEL, "EntryModel+Wallet.swift"): source("extension EntryModel {", 100),
    os.path.join(VIEW, "EntrySheet.swift"): source("struct EntrySheet: View {", 250),
    os.path.join(VIEW, "EntrySheet+Deck.swift"): source("extension EntrySheet {", 100),
    os.path.join(DESIGN, "TagLine.swift"): source("struct TagLine: View {", 100),
    os.path.join(DESIGN, "TagLine+Values.swift"): source("extension TagLine {", 50),
    os.path.join(CORE, "Wallet.swift"): source("public struct Wallet {", 250),
    os.path.join(CORE, "ClosedRange+Weeks.swift"): source("public extension ClosedRange {", 10),
    os.path.join(KIT, "Store", "Database", "AppDatabase.swift"): source("public final class AppDatabase {", 50),
    os.path.join(STORE, "AppDatabase+WalletWrite.swift"): source("public extension AppDatabase {", 10),
    os.path.join(TESTS, "WalletTests+Setup.swift"): source("extension WalletTests {", 10),
}
CASES = [
    (
        "extension の無い + のファイル",
        {os.path.join(CORE, "Wallet+Balance.swift"): source("public extension Entry {", 10)},
        "error: Wallet+Balance に extension Wallet が無い",
    ),
    (
        "400 行を超えたファイル",
        {os.path.join(VIEW, "EntryCard.swift"): source("struct EntryCard: View {", 401)},
        "error: 1 つのファイルは 400 行までにする",
    ),
    (
        "古い Output の話題のファイル",
        {os.path.join(MODEL, "EntryModelOutput+Wallet.swift"): source("extension EntryModel.Output {", 10)},
        "error: <型>ModelOutput+<話題> は使わない",
    ),
]
NOTICE_CASES = [
    (
        "300 行を超えたファイル",
        {os.path.join(VIEW, "EntryCard.swift"): source("struct EntryCard: View {", 301)},
        "notice: 300 行を超えた",
    ),
    (
        "本体に戻せる話題",
        {os.path.join(MODEL, "EntryModel+Voice.swift"): source("extension EntryModel {", 20)},
        "notice: 話題のファイルは EntryModel に戻せる",
    ),
    (
        "State に戻せる Fields",
        {os.path.join(MODEL, "EntryModel+Fields.swift"): source("extension EntryModel {", 20)},
        "notice: EntryModel+State に戻せる",
    ),
    (
        "State に戻せる値の型",
        {os.path.join(MODEL, "EntryModel+Closing.swift"): "extension EntryModel {\n    struct Closing {\n    }\n}\n"},
        "notice: 80 行までの値の型は EntryModel+State に戻せる",
    ),
    (
        "本体に戻せる画面の拡張",
        {os.path.join(VIEW, "EntrySheet+Header.swift"): source("extension EntrySheet {", 20)},
        "notice: EntrySheet のファイルに戻せる",
    ),
    (
        "親のファイルに戻せる入れ子の型の拡張",
        {os.path.join(CORE, "WalletKind+Role.swift"): source("public extension Wallet.Kind {", 10)},
        "notice: Wallet のファイルに戻せる",
    ),
    (
        "本体に戻せる Core の拡張",
        {os.path.join(CORE, "Wallet+Balance.swift"): source("public extension Wallet {", 20)},
        "notice: Wallet のファイルに戻せる",
    ),
]


def write(root, files):
    for relative, text in files.items():
        path = os.path.join(root, relative)
        os.makedirs(os.path.dirname(path), exist_ok=True)

        with open(path, "w", encoding="utf-8") as file:
            file.write(text)


def run(files, report=False):
    with tempfile.TemporaryDirectory() as root:
        write(root, {**BASE, **files})
        command = [sys.executable, "-I", CHECK, "--root", root] + (["--report"] if report else [])
        return subprocess.run(command, capture_output=True, text=True, check=False)


def main():
    failures = []
    result = run({}, report=True)

    if result.returncode != 0 or result.stdout.strip() != "0 件の誤り、0 件の知らせ":
        failures.append(f"error: 正しいファイル: 出力が違う\n{result.stdout}{result.stderr}")

    for name, files, expected in CASES:
        result = run(files)

        if result.returncode == 0 or expected not in result.stdout or len(result.stdout.strip().split("\n")) != 1:
            failures.append(f"error: {name}: 出力が違う\n{result.stdout}{result.stderr}")

    for name, files, expected in NOTICE_CASES:
        quiet = run(files)
        result = run(files, report=True)
        notices = [line for line in result.stdout.split("\n") if "notice:" in line]

        if quiet.returncode != 0 or quiet.stdout.strip() or len(notices) != 1 or expected not in notices[0]:
            failures.append(f"error: {name}: 出力が違う\n{result.stdout}{result.stderr}")

    print("\n".join(failures))
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
