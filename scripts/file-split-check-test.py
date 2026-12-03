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
REVIEW = os.path.join(APP, "FeatureModels", "Screens", "Review")
REVIEW_MODEL = {os.path.join(REVIEW, "Model", "ReviewModel.swift"): "final class ReviewModel {\n" + "    let value = 0\n" * 250 + "}\n"}
STORE = os.path.join(KIT, "Store", "Writes", "Methods")
TESTS = os.path.join("ios", "Packages", "KakeibotKit", "Tests", "CoreTests")
KOTLIN = os.path.join("com", "yossibank", "kakeibot")
KT_SHARED = os.path.join("android", "featuremodels", "src", "main", "kotlin", KOTLIN, "featuremodels", "shared", "model")
KT_MODEL = os.path.join("android", "featuremodels", "src", "main", "kotlin", KOTLIN, "featuremodels", "screens", "entry", "model")
KT_VIEW = os.path.join("android", "app", "src", "main", "kotlin", KOTLIN, "features", "screens", "entry", "view")
KT_TESTS = os.path.join("android", "featuremodels", "src", "test", "kotlin", KOTLIN, "featuremodels", "screens", "entry", "model")


def source(head, lines):
    return head + "\n" + "    let value = 0\n" * lines + "}\n"


def kotlin(head, lines):
    return head + "\n" + "    val value = 0\n" * lines + "}\n"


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
    os.path.join(STORE, "AppDatabase+Wallet.swift"): source("public extension AppDatabase {", 10),
    os.path.join(TESTS, "WalletTests+Setup.swift"): source("extension WalletTests {", 10),
    os.path.join(KT_MODEL, "EntryModel.kt"): kotlin("class EntryModel {", 250),
    os.path.join(KT_MODEL, "EntryModelState.kt"): kotlin("class EntryModelState {", 250),
    os.path.join(KT_MODEL, "EntryModelInput.kt"): kotlin("class EntryModelInput {", 10),
    os.path.join(KT_MODEL, "EntryModelOutput.kt"): kotlin("class EntryModelOutput {", 250),
    os.path.join(KT_MODEL, "EntryModelWallet.kt"): kotlin("fun EntryModel.setWallet() {", 100),
    os.path.join(KT_MODEL, "EntryModelSaved.kt"): kotlin("internal data class EntryModelSaved {", 100),
    os.path.join(KT_VIEW, "EntrySheet.kt"): kotlin("fun EntrySheet() {", 250),
    os.path.join(KT_VIEW, "EntrySheetDeck.kt"): kotlin("fun EntrySheetDeck() {", 100),
    os.path.join(KT_TESTS, "EntryModelOutputTest.kt"): kotlin("class EntryModelOutputTest {", 350),
    os.path.join(KT_SHARED, "EditFlow.kt"): kotlin("class EditFlow {\n    class State {\n    }", 150),
    os.path.join(KT_SHARED, "EditFlowSource.kt"): kotlin("interface EditFlowSource {", 20),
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
    (
        "400 行を超えた Kotlin のファイル",
        {os.path.join(KT_VIEW, "EntryCard.kt"): kotlin("fun EntryCard() {", 401)},
        "error: 1 つのファイルは 400 行までにする",
    ),
    (
        "古い Output の話題の Kotlin のファイル",
        {os.path.join(KT_MODEL, "EntryModelOutputWallet.kt"): kotlin("val EntryModelOutput.wallets: Int get() {", 10)},
        "error: <型>ModelOutput<話題>.kt は使わない",
    ),
    (
        "モデルの中の State",
        {os.path.join(KT_MODEL, "EntryModel.kt"): kotlin("class EntryModel {\n    class State {\n    }", 250)},
        "error: EntryModel の中に State を置かない",
    ),
    (
        "型の無い枠のファイル",
        {os.path.join(KT_MODEL, "EntryModelInput.kt"): kotlin("class EntryInput {", 10)},
        "error: EntryModelInput.kt に class EntryModelInput が無い",
    ),
    (
        "Model/ に置いた話題",
        {**REVIEW_MODEL, os.path.join(REVIEW, "Model", "ReviewModel+Goal.swift"): source("extension ReviewModel {", 100)},
        "error: モデルの話題のファイルは、Model/ の隣の Topics/ に置く",
    ),
    (
        "Topics/ に置いた枠",
        {**REVIEW_MODEL, os.path.join(REVIEW, "Topics", "ReviewModel+State.swift"): source("extension ReviewModel {", 100)},
        "error: Topics/ には、モデルの話題のファイル",
    ),
    (
        "ファイルと子フォルダが混ざる Swift のフォルダ",
        {os.path.join(DESIGN, "Tag", "TagBadge.swift"): source("struct TagBadge: View {", 10)},
        "error: 1 つのフォルダには、Swift のファイルか子フォルダのどちらかだけを置く",
    ),
    (
        "ファイルと子フォルダが混ざる Kotlin のフォルダ",
        {os.path.join(KT_VIEW, "parts", "EntryDeck.kt"): kotlin("fun EntryDeck() {", 10)},
        "error: 1 つのフォルダには、Kotlin のファイルか子フォルダのどちらかだけを置く",
    ),
    (
        "桁のそろわない数字",
        {
            os.path.join(CORE, "Wallet+V1_2.swift"): source("public extension Wallet {", 10),
            os.path.join(CORE, "Wallet+V1_10.swift"): source("public extension Wallet {", 10),
        },
        "Wallet+V1_2.swift:1: error: ファイルの名前の数字は、桁をそろえる",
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
    (
        "300 行を超えた Kotlin のファイル",
        {os.path.join(KT_VIEW, "EntryCard.kt"): kotlin("fun EntryCard() {", 301)},
        "notice: 300 行を超えた",
    ),
    (
        "本体に戻せる Kotlin の話題",
        {os.path.join(KT_MODEL, "EntryModelVoice.kt"): kotlin("suspend fun EntryModel.listen() {", 20)},
        "notice: 話題のファイルは EntryModel に戻せる",
    ),
    (
        "Output に戻せる出す値だけの話題",
        {os.path.join(KT_MODEL, "EntryModelRecent.kt"): kotlin("val EntryModelOutput.recent: Int get() {", 20)},
        "notice: 話題のファイルは EntryModelOutput に戻せる",
    ),
    (
        "State に戻せる Kotlin の Fields",
        {os.path.join(KT_MODEL, "EntryModelFields.kt"): kotlin("class EntryModelFields {", 20)},
        "notice: EntryModelState に戻せる",
    ),
    (
        "本体に戻せる画面の区切り",
        {os.path.join(KT_VIEW, "EntrySheetHeader.kt"): kotlin("fun EntrySheetHeader() {", 20)},
        "notice: EntrySheet のファイルに戻せる",
    ),
    (
        "Topics/ から隣の Model/ の本体に戻せる話題",
        {**REVIEW_MODEL, os.path.join(REVIEW, "Topics", "ReviewModel+Goal.swift"): source("extension ReviewModel {", 20)},
        "notice: 話題のファイルは ReviewModel に戻せる",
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
