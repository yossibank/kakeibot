# 開発

> [!NOTE]
> 要る道具と、よく使うコマンドが分かる。
> 実行環境の版は [README](../README.md#-実行環境) にある。

## 🧰 道具

Xcode と [Homebrew](https://brew.sh/) が要る。Android は [Android Studio](https://developer.android.com/studio) と、その SDK が要る。ほかの道具は `make setup` で入る。

| 道具 | 使い道 |
| --- | --- |
| [jq](https://jqlang.org/) | テストに使うシミュレーターを選ぶ（`scripts/find-simulator.sh`）。JSON を整形する（`scripts/json-format.sh`） |
| [ktlint](https://pinterest.github.io/ktlint/) | Kotlin を整形し、書き方を確かめる（`android/.editorconfig`）。版は Makefile の `KTLINT_VERSION` にそろえる |
| [Mint](https://github.com/yonaskolb/Mint) | SwiftFormat と LicensePlist の版をそろえる（`Mintfile`） |
| [pre-commit](https://pre-commit.com/) | commit の前の確認を動かす |
| [xcbeautify](https://github.com/cpisciotta/xcbeautify) | ビルドとテストの出力を読みやすくする |

> [!NOTE]
> commit の前に pre-commit が、ステージした Swift・Kotlin・JSON を整形する。直したファイルがあると commit は止まるので、`git add` して commit し直す。

## 🚀 コマンド

よく使うコマンドを、次の表に挙げる。

| 対象 | コマンド |
| --- | --- |
| 道具を入れ、hook を入れる | `make setup` |
| Xcode でワークスペースを開く | `make open` |
| ブランチのワークツリーを Xcode で開く | `make open BRANCH=feat/...` |
| 変更の確認（見るものは表の下にある。出力は成否と失敗の箇所と飛ばした段だけ） | `make verify` |
| 文書の一致と書き方とそろえる語、JSON の整形、テストと筋書きの一覧の一致を確かめる（文書だけの変更） | `make verify-docs` |
| 筋書きの一覧の、区分ごとの件数と違いの一覧 | `make scenarios` |
| ファイルの大きさと分け方の知らせ（止めない。下の注） | `make layout-report` |
| iOS のビルド（シミュレーター） | `make build` |
| テストのコンパイルだけ（走らせない） | `make test-build` |
| テスト（`ios/Kakeibot.xctestplan`、シミュレーター。出力は `.build/test.log` にも残る） | `make test` |
| 端末の中のモデルの正しさ（声の入力・一手の理由・総評）。`make test` では走らず、合格の数と文を出す | `make test-model` |
| 画面の部品を PNG に描く（下の注） | `make snapshot SNAPSHOT=widget` |
| Android のビルド（デバッグの APK） | `make android-build` |
| Android の Core・Store・画面のモデルのテスト | `make android-test` |
| Swift の並びの直しと、Swift・Kotlin・JSON の整形 | `make format` |
| ライセンスの一覧を作り直す（部品やフォントを足した時） | `make licenses` |

`make verify` は、次のものを確かめる。

- 文書・JSON・筋書きの一覧（`make verify-docs` と同じ）
- 書き方と設計と並び
- コメント
- 余白
- 画面のモデルと `AppModel` の `State` の直下と `Input`
- Android の入力を持つモデルの作り方
- ファイルの大きさと、Swift の `+` のファイル・Kotlin の枠と話題のファイルの分け方
- フォルダの中身（ファイルか子フォルダか）と、ファイルの名前の数字の桁
- 画面が `state` を読む深さと、モデルの `Task` の持ち主
- 依存
- iOS の警告
- 両 OS のテストとビルド

手元の Xcode が Makefile の `XCODE_VERSION` より古い時は、次のようになる。

- `make verify` は app-build を流さず、`SKIP app-build（Xcode 27 が要る。手元は 26.3）` と出す。
- `make verify` は失敗にならず、最後の行に飛ばした段の名前が出る。
- Xcode でビルドする、ほかの `make` は `NG` を出して止まる。

`make layout-report` は、file-split-check の `--report` を流す。`make verify` は止める物だけを出す。知らせは、このコマンドで見る。

知らせの決まりは、[ファイルの分け方](architecture-naming.md#-ファイルの分け方)にある。

モデルの検査の Swift の側は、`ios/Tools/ModelCheck` の Swift のパッケージである。swift-syntax で構文木を読み、デバッグのビルドで `swift run` する。

初めのビルドは 80 秒ほどかかり、2 回目からは 5 秒ほどで終わる。Kotlin の State と Input は、`scripts/state-check.py` が見る。`<名前>ModelState`・`<名前>ModelInput` と、`EditFlow` の入れ子の `State` を読む。

`make snapshot` は claude-config の `ui-snapshot` を使う。セットは `.claude/snapshots/` の下の名前で、出力は `.build/snapshots/<セット>/` に出る。

## 📏 決まりの守らせ方

決まりは、次の順で強い物に守らせる。

1. コンパイラ・モジュールの分け方・アクセス制御
2. 構文木を読む検査（swift-syntax）
3. 正規表現の検査
4. 文書

検査が守らせている決まりは、文書に理由だけを残す。決まりの一覧や、モデルごとの例外の表は書かない。

| 種類 | 扱い |
| --- | --- |
| 不具合につながる物 | `make verify` で止める |
| ファイルの大きさや並びなど、整え方 | 知らせるだけにする。`make layout-report` で見る |

決まりの数には、上限を置く。部品の語尾の表は、20 語までにする。決まりを足す時は、守らせる検査を一緒に足すか、ほかの決まりを 1 つ消す。

## 🪜 スクリーンショットを撮って置く

文書に画面の画像を載せる時は、`make snapshot` の PNG を使い、次の順で置く。

1. 当たるセットを `make snapshot SNAPSHOT=<セット>` で描く。
2. `.build/snapshots/<セット>/index.jsonl` の名前を見て、載せる画面のライトとダークの PNG を選ぶ。
3. 選んだ PNG を `docs/images/screens/<セット>/` に写す。
4. 文書には `<picture>` で置き、ライトとダークを出し分ける。幅は `width="280"` にする。

```html
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/screens/<セット>/<名前>-dark.png">
  <img src="images/screens/<セット>/<名前>-light.png" width="280" alt="<画面の説明>">
</picture>
```

## 📱 画面を直接開く

DEBUG のビルドは、起動の引数 `-open` で設定の画面を直接開く。`settings` なら設定のシートを、`SetupItem` の名前（`homeSections` など）ならその画面を開く。

```sh
xcrun simctl launch booted com.yossibank.kakeibot -open homeSections
```

## 🧪 申請の前に実機で回る

App Store に送る前に、TestFlight のビルドを実機に入れて、キーボードを出す画面を回る。各画面で入力欄を押し、固まらないこととキーボードの上に欄が見えることを確かめる。

- [ ] 入力シートのメモと品目の名前
- [ ] カテゴリの編集の名前とタグ
- [ ] テンプレートの編集の名前とメモ
- [ ] 口座・固定費・ポイントの規則・テーマ・目標の編集
- [ ] ホームのテンプレートの棚、記録の検索、アイコンの文字

> [!IMPORTANT]
> シミュレーターで入力の画面を確かめる時は、画面のキーボードを出す。DeviceHub の「Device → Keyboard」を開く。「Toggle Software Keyboard」を押す。
>
> 文字を送る操作（`axe type` や Mac のキーボードでの入力）をすると、画面のキーボードは引っ込む。文字は、画面のキーを座標で押して入れる。引っ込んだ時は、端末を起動し直す。
