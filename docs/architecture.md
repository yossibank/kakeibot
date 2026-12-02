# 構成

> [!NOTE]
> kakeibot の今の形のうち、共通の iOS の構成から外れた点と、kakeibot だけの事実が分かる。
> 共通の形は [claude-config の ios-architecture](https://github.com/yossibank/claude-config/blob/main/docs/app/ios-architecture.md) にある。
> 手元の置き場所は、claude-config の `docs/app/ios-architecture.md` である。

## 🛠️ 使う技術

iOS の言語は Swift 6 で、ほかの技術は共通の形と同じである。画面と保存を選んだ理由は、decisions の[画面の作り](decisions/ios.md#画面の作り)と [DB](decisions/storage.md#db) にある。Android の技術は [architecture-android](architecture-android.md) にある。

両 OS の分け方とそろえ方は、[decisions/build.md の「共通化」](decisions/build.md#共通化)にある。

## 📂 リポジトリ

共通の木に、次のものを足している。足したものの種類で、小見出しを分ける。

### Android

| パス | 中身 |
| --- | --- |
| `android/` | Android の Gradle のプロジェクト。中身は [architecture-android](architecture-android.md) にある |
| `android/.editorconfig` | claude-config の `kotlin-core.md` に合わせた ktlint の設定。`make format` と pre-commit で直し、`make verify` で確かめる |

### 確かめるスクリプト

| スクリプト | 見るもの | 走る make |
| --- | --- | --- |
| `scripts/docs-check.py` | 文書と実物の一致。見るものは下の箇条書きにある | `make verify-docs` |
| `scripts/docs-check-test.py` | `docs-check.py` の届く文書とそろえる語の検査を、仮の文書に通して確かめる | `make verify-docs` |
| `scripts/scenarios-check.py` | 画面のモデルのテストと [scenarios](../spec/scenarios.md) の一覧の一致。`make scenarios` で区分ごとの件数を出す | `make verify-docs` |
| `scripts/scenarios-check-test.py` | `scenarios-check.py` を、仮のテストと一覧に通して確かめる | `make verify-docs` |
| `scripts/json-format.sh` | `spec/fixtures/` と `store/` の JSON の整形。`make format` と pre-commit で直す | `make verify-docs` |
| `scripts/spacing-check.py` | 余白・間隔・角の丸みの数値が 4 の倍数か。2 以下と、式の中の値は見ない | `make verify` |
| `ios/Tools/StateCheck` | Swift のモデルの `State`・`Input` が [architecture-parts-state](architecture-parts-state.md) に沿うか。swift-syntax で読む | `make verify` |
| `ios/Tools/StateCheck` のテスト | 検査を、仮の State と Input に通して確かめる。`state-check-tool-test` の段 | `make verify` |
| `scripts/state-check.py` | Kotlin のモデルの `State`・`Input`（`<名前>ModelState`・`<名前>ModelInput`）。`State` は知らせ・裸の値・書ける `var`、`Input` は `Job`・実行中の印を見る | `make verify` |
| `scripts/state-check-test.py` | `state-check.py` を、仮の Kotlin の State と Input に通して確かめる | `make verify` |
| `scripts/saver-check.py` | Android の `fields` を持つモデルを、`rememberSaveable` と `Saver` で作るか。決まりは [architecture-android-app](architecture-android-app.md) にある | `make verify` |
| `scripts/saver-check-test.py` | `saver-check.py` を、仮のモデルと画面に通して確かめる | `make verify` |
| `scripts/file-split-check.py` | Swift と Kotlin のファイルの大きさと分け方。`--report` で、止めない知らせも出す | `make verify`・`make layout-report` |
| `scripts/file-split-check-test.py` | `file-split-check.py` を、仮のファイルに通して確かめる | `make verify` |
| `scripts/boundary-check.py` | 画面が `state` の先を 3 段より深く読むか、モデルの `Task` が `runtime` の外にあるか。[architecture-parts-state](architecture-parts-state.md#モデルの-task-は-runtime-に持つ) に沿うかを見る | `make verify` |
| `scripts/boundary-check-test.py` | `boundary-check.py` を、仮の画面とモデルに通して確かめる | `make verify` |
| `scripts/no-warnings.sh` | アプリのビルドを包み、外のパッケージを除いた `warning:` で失敗にする。差分ビルドなので、組み直したファイルの警告だけを見る | `make verify` |
| `scripts/xcode-version.sh` | 手元の Xcode が Makefile の `XCODE_VERSION` 以上か。足りない時、`make verify` は app-build を飛ばし、`make build` などは止まる | `make verify`・`make build`・`make test-build`・`make test`・`make test-model` |
| claude-config の `docs-check.py` | `.md` の書き方を、全部のファイルにかける | `make verify-docs` |
| claude-config の `swift-style-check.py`・`kotlin-style-check.py` | `.swift` と `.kt` の書き方を、全部のファイルにかける | `make verify` |

`scripts/docs-check.py` は、次のものを見る。

- リンク先とその見出し、Makefile の入口
- [architecture-packages](architecture-packages.md) と [architecture-packages-app](architecture-packages-app.md) のフォルダの木
- fixtures の `description` と `summary`
- `Package.swift` のテストのターゲットと、テストプランの中身が一致するか
- `docs/`・`spec/` の `.md` が、README の文書の表か[決定の索引](decisions/README.md)からリンクされているか
- claude-config のそろえる語の表の、使わない語（コードとリンク先は除く）

### spec と store

| パス | 中身 |
| --- | --- |
| `spec/` | `export-format.md`、`fixtures.md`、`fixtures/`、`scenarios.md`、`scenarios/` |
| `spec/scenarios/` | 画面のモデルのテストを iOS と Android で結び付けた一覧（`models.tsv`） |
| `spec/fixtures/` | フォルダ名は、Core のフォルダ名の小文字にそろえる |
| `.claude/rules/` | spec の文書の役割 |
| `store/ja/`・`en-US/`・`app-id.txt` | App Store の掲載情報と ID |
| `store/screenshots/` | ストアに出す画像。大きさごとのフォルダに置き、元の画面は `raw/` |

### スナップショット

| パス | 中身 |
| --- | --- |
| `.claude/snapshots/` | `ui-snapshot` で描くセット。名前は描く場所（`tabs-`・`entry-`・`settings-`・`components`・`widget`・`store`）で始める |
| `.claude/snapshots/store/` | `store/screenshots/raw/` の画面に文言を重ね、ストアのスクリーンショットを描く |
| `scripts/snapshot-scroll.py` | セットの `patch.py` から呼ぶ。スクロール・ガラスの効果・UIKit の部品・入力欄を、描ける形に差し替える |

## 📱 ios

ターゲットと ID は、共通の形の `<App>` を `Kakeibot` にしたものである。ほかに、次のものを持つ。

| 項目 | アプリ | ウィジェット |
| --- | --- | --- |
| アプリアイコン | Icon Composer の `AppIcon.icon`（ホワイト） | |
| アイコンの色違い | 設定で選べる色違いは、同じフォルダの `AppIcon-<色>.icon` | |
| アイコンの見本 | `Assets.xcassets` の `AppIconYen`・`AppIconDial`。設定の見本に描く、アイコンと同じ絵の複製 | |
| 同梱のフォント | `Kakeibot/Fonts` の TTF と、そのライセンスの文。Info.plist の `UIAppFonts` で読む | アプリのものを `WidgetFonts` で読む |
| Pro の商品 | ID は `com.yossibank.kakeibot.pro`（買い切り、ファミリー共有あり）。手元で試す設定は `ios/Kakeibot.storekit` | |
| カメラ | 撮る許可の文は、ビルド設定の `INFOPLIST_KEY_NSCameraUsageDescription` に置く | |
| 共有の受け入れ | Info.plist の `CKSharingSupported`。AppFeature の `AppDelegate` が、シーンの delegate を差し替えて共有のリンクを受け取る | |

`license_plist.yml` には、同梱のフォントと配布元のライセンスを手で足す。

### 署名

| 項目 | 状態 |
| --- | --- |
| チーム | `6WHPY5MQSB`（Apple Developer Program に加入済み） |
| 登録済みの端末 | 自分の iPhone 1 台 |
| 開発用の証明書 | 2027-01-25 まで |
| プロファイル | 2027-10-10 まで |
| 配布用の証明書 | Archive の時に Xcode がクラウドで管理するものを使う |

## 📦 パッケージ

依存の向きと KakeibotKit のフォルダの木は、[architecture-packages](architecture-packages.md) にある。KakeibotApp のフォルダの木と中身は、[architecture-packages-app](architecture-packages-app.md) にある。

## 🧪 テスト

テストの形は、共通の形に `SyncTests` と `AppWidgetTests` を足したものである。Core のテストは、fixtures を全部通す。Store の `RecordColumnTests` は、Core の型の列の名前が表と合うかを確かめる。

テストの補助は、使う範囲で置き場所を分ける。

| 使う範囲 | 置き場所 |
| --- | --- |
| 1 つのテストターゲット | そのターゲットの直下の `Support/`。例は `StoreTests/Support/`・`FeaturesTests/Support/` |
| 複数のテストターゲット | `Tests/TestSupport/` のターゲット |
| 1 つのテストの型 | その型の `+Setup.swift` か、同じファイル |

テストのフォルダは、共通の形の「名前の決まり」でソースにそろえる。`Shared` のテストを子フォルダに分けないことのほかに、次のものが外れる。

| テスト | 置き場所 |
| --- | --- |
| `Store/Queries`・`Store/Writes` | `Methods/`・`Types/` に分けない |
| `Store/Records` | `Protocols/`・`Rows/`・`SettingKeys/`・`Values/` に分けない |
| `Store/Sync` | `Share/`・`Change/` に分ける |
| `FeatureModels` のテスト | テストのターゲットを分けず、`FeaturesTests/` に置く。フォルダは `Screens/`・`Shared/` の形にそろえる |
| `TestSupport` のテスト | `TestSupport` にテストのターゲットが無いので、`FeaturesTests/Shared/` に置く |
| `Notifications` のテスト | テストのターゲットが無いので、`AppFeatureTests/Notifications/` に置く |
| 画面をまたぐ流れのテスト（`ScreenFlowTests`） | `FeaturesTests/Screens/` の直下に置く。1 つの DB に 4 つのタブと入力・設定のモデルを立てる |
| 送る順番のテスト（`SyncSendOrderTests`） | `SyncTests/` の直下に置く。CKSyncEngine の送る列と iCloud は、テストの中の型で代える |
