# 名前と置き場所

> [!NOTE]
> フォルダとファイルの名前の決まりと、ファイルの分け方、1 つの概念のファイルを層ごとにどこへ置くかが分かる。
> フォルダの今の形は [architecture-packages](architecture-packages.md) にある。

## 📏 名前の決まり

共通の決まりは、claude-config の `docs/app/ios-naming.md` にある。Swift のファイルは `dotclaude/rules/swift-core.md` に従う。ここには、次の決まりを足す。

| 対象 | 決まり |
| --- | --- |
| Migrations | ファイルと型は、3 桁の通し番号で付ける。複数の番号から呼ぶ固定の SQL は `Migration<役割>` に置く |
| fixtures | `Core/Concepts/` のフォルダ名を小文字にして置く |
| `Features/Screens/Settings/` | 子フォルダが 20 を超えたら、下の表の領域の子フォルダでまとめる |
| 設定の一覧の画面 | 型は `<単数>ListModel`・`<単数>ListView`・`<単数>Board` にする |
| `Features/Shared/SettingsParts/` | ファイルの頭に `Settings` を付ける。Core の型の拡張（`<型>+<役割>`）は除く |
| `AppWidget/Widgets/` | コントロールの `kind` の文字列は、フォルダを移しても変えない |
| DesignSystem の題材のフォルダ | `Budget/`・`Date/`・`Entry/`・`Tag/`・`Template/` |
| お知らせの版の中身 | `WhatsNew/Releases/` の `WhatsNewRelease+V<版>.swift` に 1 版ずつ置く。版の `.` は `_` にし、まん中の数は 2 桁にする（`V1_01_0`） |
| お知らせの使い方のコマ | 1 つの機能のコマ（`WhatsNew<機能>Scene`）は `WhatsNew/Scenes/` に置く。コマを選ぶ `WhatsNewScene` は `Parts/` に残す |

設定の画面をまとめる時は、次の領域に分ける。入口の `Menu/` は、まとめずに残す。

| 画面のフォルダ | 領域 |
| --- | --- |
| `Budgets/` | `Book/` |
| `Categories/` | `Book/` |
| `MonthStartDay/` | `Book/` |
| `Recurring/` | `Book/` |
| `RewardRules/` | `Book/` |
| `Stamps/` | `Book/` |
| `Templates/` | `Book/` |
| `Wallets/` | `Book/` |
| `AppIcons/` | `Look/` |
| `HomeSections/` | `Look/` |
| `LaunchScreen/` | `Look/` |
| `Themes/` | `Look/` |
| `ThemeStyle/` | `Look/` |
| `WidgetGuide/` | `Look/` |
| `Backup/` | `Data/` |
| `Reminder/` | `Data/` |
| `Sync/` | `Data/` |

画面の組み立てと通知とウィジェットの方式は、[architecture-screens](architecture-screens.md) にある。

## 📂 ファイルの分け方

1 つのファイルには、1 つの型と、その拡張を置く。分けてよいのは、次の表の形だけである。

| 層 | 本体のファイル | 分けてよいファイル |
| --- | --- | --- |
| 画面のモデル | `<名前>Model.swift`。クラス・init・`Dependencies`・`Runtime`・`run()`・操作 | 枠の `+State`・`+Input`・`+Output` と、大きい時の話題 |
| 画面 | `<画面>View.swift` か `<画面>Sheet.swift`。`body` と、そこだけで使う部品 | 大きい時だけ、画面の区切りの `+<区切り>`（`RecordsView+Day`） |
| 部品 | 1 つの部品。`DesignSystem` と `Features` の部品が当たる | 寸法・色と表示用の値の計算の `+Values` |
| Core | 1 つの型 | 大きい時だけ、話題の `+<話題>` |
| Store | 読み出しは `AppDatabase+<型>Query`、書き込みは `AppDatabase+<Core の型>` | 表の行は `Rows/` の `<型>+Record` |
| テスト | 試す型ごとに 1 つ | `<テストの型>+<話題>` |

画面のモデルは、次のファイルに分ける。

| ファイル | 入れる物 |
| --- | --- |
| `+State` | `State`・`Fields`・`Presented`・`Notices`・`Submodels`・`Work`。`State` だけが使う値の型も置く |
| `+Input` | `Input` |
| `+Output` | `Output` と、話題に入らない出す値 |
| `+Fields`・`+Presented` | `+State` が 300 行を超える時に、先に分ける |
| `+<型>` | 80 行を超える値の型（`WalletEditModel+Source`） |
| `+<話題>` | 本体か `+Output` が 300 行を超える時に分ける。話題の操作と出す値を一緒に置く |

- `State` が型の別名だけのモデル（`ErrorNoticeState`）は、`+State` を作らない。
- `Model/` に分けたモデルの話題のファイルは、隣の `Topics/` に置く。枠と値の型は `Model/` に残す。
- `<型>ModelOutput+<話題>` のように、出す値だけを別の名前で分けない。
- 画面は、役割の名前（`+Actions`・`+Sheets`・`+Rows`）で分けない。
- `#if DEBUG` で包んだファイルは、分けずに置く。
- 型をまたぐ文言は、名前空間の `enum` の `<頭>Text` に置く（`BillText`・`PeriodText`）。
- 表の名前だけの行は、`Records/Protocols/StoreRecord.swift` にまとめる。

ファイルの大きさは、次の数で見る。

| 行の数 | 扱い |
| --- | --- |
| 300 を超える | 知らせる。分けるか、小さくできないかを見る |
| 400 を超える | `make verify` が止める |

知らせは `make layout-report` で見る。`+` のファイルを本体に戻しても 300 行に収まる時も、知らせる。

### 一覧で並ぶ順

Xcode と GitHub は、ファイルを名前の順に並べる。どちらで見ても同じ順になるように、次の決まりで置く。

| 決まり | 理由 |
| --- | --- |
| 1 つのフォルダには、ファイルか子フォルダのどちらかだけを置く | GitHub は子フォルダを先に出し、ファイルと混ざると順が変わる |
| ファイルの名前の数字は、桁をそろえる | 桁が違うと、GitHub では `V1_10_0` が `V1_1_0` の前に来る |
| モデルの話題のファイルは `Topics/` に置く | 枠（`+State` など）が、話題の間に散らばらない |

`make verify` の `file-split-check` が、この 3 つを止める。テストのフォルダは、1 つ目と 2 つ目の決まりから除く。

`+` のファイルは、GitHub では本体の前に並ぶ。記号の順で決まるので、そのままにする。

### Kotlin のファイル

Android も同じ決まりで分ける。Kotlin は、ファイルの名前に `+` を使えず、入れ子の型をほかのファイルに書けない。

そこで、`+` を抜いた名前のファイルの頭に、同じ名前の型を置く。

| iOS | Android | 入れる物 |
| --- | --- | --- |
| `EntryModel.swift` | `EntryModel.kt` | クラス・`Dependencies`・`Runtime`・操作。画面が名前で書く enum と sealed（`EntryModel.Field`）も置く |
| `EntryModel+State.swift` | `EntryModelState.kt` | `class EntryModelState`。`Fields`・`Presented` などの枠は、中に入れ子で置く |
| `EntryModel+Input.swift` | `EntryModelInput.kt` | `class EntryModelInput` |
| `EntryModel+Output.swift` | `EntryModelOutput.kt` | `class EntryModelOutput`。話題に入らない出す値を、メンバーで書く |
| `EntryModel+Fields.swift` | `EntryModelFields.kt` | State が 300 行を超える時に、`class EntryModelFields` を外に出す。`Presented` も同じ |
| `EntryModel+<話題>.swift` | `EntryModel<話題>.kt` | 本体か Output が 300 行を超える時だけ作る。話題の拡張関数と拡張プロパティを一緒に置く |
| `EntryModel+<型>.swift` | `EntryModel<型>.kt` | 80 行を超える値の型。`EntryModelSaved.kt` が当たる |
| `EntrySheet+<区切り>.swift` | `EntrySheet<区切り>.kt` | 画面が 300 行を超える時だけ作る。`EntrySheetDeck.kt` が当たる |

- モデルの中に、`State`・`Input`・`Output` を入れ子で書かない。小さいモデルも分ける。
- `Topics/` は作らない。フォルダを分けるとパッケージが変わり、話題の拡張関数に `import` が要るからである。
- 出す値だけを `EntryModelOutput<話題>.kt` に分けない。
- 画面のファイルは、`Parts`・`Body`・`Layout`・`Rows` のような役割の名前で分けない。
- 本体のファイルに一緒に置ける型は、本体の名前で始まる型だけである（`TemplateEditModelSaved`）。
- 行の数の扱いは、Swift と同じである。`make verify` の `file-split-check` が、次の物を止める。
  - 400 行を超えたファイル
  - `<型>ModelOutput<話題>.kt` のファイル
  - 同じ名前の型の無い枠のファイルと、モデルの中の枠

## 🏷️ 名前の付け方

名前の決まりの表で決まらない名前は、次の決まりで付ける。

### 拡張のファイル

拡張のファイル（`<型>+<役割>.swift`）の `<型>` は、次のとおりに書く。

| 拡張する型 | 書き方 | 例 |
| --- | --- | --- |
| 入れ子の型 | 親から `.` を抜いてつなげる。親は省かない | `AppDatabaseWalletWriteError+Message` |
| 標準の型 | 型引数を絞っても、標準の型の名前のまま書く | `ClosedRange<LocalDate>` は `ClosedRange+Weeks` |

`<役割>` は、足す物か話題の名前にする。ファイルの名前は、中の主な型か話題に合わせる。

モデルと画面で同じ話題を指す時は、同じ語を使う。資産のタブは、`Reward`・`Wallets` をモデルと画面の両方に使う。

### 層をまたぐ語

同じ語が層で違うものを指す所は、次のとおりに読み分ける。

| 語 | 指すもの |
| --- | --- |
| `<型>+Record`・`StoreRecord` | Core の型を写した表の行。`Store/Records/` に置く |
| `Records`・`QuickRecord`・`WidgetRecord` | 記録（`Entry`）。画面とウィジェットの名前に使う |
| `SyncRecord` | 同期で送り受けする行 |
| `EntryCategory` | Core の型と、`Store/Writes/Methods/` の拡張の名前 |
| `Category` | 画面（`CategoryListModel`）と、読み出しの型（`CategoryList`）の名前。`Entry` を略す |

読み出しの型は、行の型と語順を入れ替えただけの名前にしない。`CalendarStamp` の読み出しは `StampBook` である。`ShelfIcon` の読み出しは `ShelfIconList` である。

### 部品の語尾

見た目の部品は、役割に合う語尾で終える。よく使う語尾は、次の表のとおりである。

| 語尾 | 役割 | 例 |
| --- | --- | --- |
| `View` | 押し込んで開く画面の本体 | `BudgetListView` |
| `Sheet` | シートで開く画面。1 件の編集は `EditSheet` と `EditModel` の対にする | `EntrySheet`・`WalletEditSheet` |
| `Board` | 設定の一覧の画面ごとの `Spec` の型。`<単数>Board` | `StampBoard` |
| `Card` | 面を持つ 1 かたまり | `StampTallyCard` |
| `Row` | 一覧の 1 行 | `SettingsMenuRow` |
| `Tile` | 格子に並べる 1 枚。`Cell` は使わない | `EntryCategoryTile` |
| `Grid` | 格子に並べる入れ物 | `SettingsTileGrid` |
| `Line` | 一覧の外で、横に並べた 1 段 | `TagLine` |
| `Section` | 見出しと中身をまとめた 1 区切り | `SettingsFormSection` |
| `Header` | 画面かカードの上の段。題と操作を並べる | `SheetHeader` |
| `Title` | 見出しの文字だけの部品 | `SectionTitle` |
| `Bar` | 横長の帯か棒 | `FloatingTabBar`・`BudgetUsageBar` |
| `Button` | 押して 1 つの操作をする部品 | `PrimaryButton` |
| `Text` | 値か文を文字で出す部品 | `AmountText` |
| `Mark` | 地を持たない小さな記号 | `SelectionMark` |
| `Badge` | 小さな地か枠に、記号か短い文字を 1 つ載せる | `IconBadge` |
| `Note` | 部品に添える短い注記。`Caption` は使わない | `SettingsNote` |
| `Scene` | お知らせの使い方のコマ | `WhatsNewScene` |
| `Layout` | SwiftUI の `Layout` に従う並べ方の型 | `TwoColumnLayout` |
| `Style` | `ButtonStyle` と `LabelStyle` に従う型 | `PressStyle` |

- 表に無い語尾も使ってよい。2 つ目の型が同じ新しい語尾を使う時に、表に足すかを決める。
- モデルの値の型は、意味で名付ける（`PendingDay`・`RefreshGate`）。
- 形容詞（`Empty`・`Failed`）で終えず、名詞の語尾（`Placeholder`）にする。
- モディファイアは `Modifier` で終えず、重ねる物か足す働きの語で終える。

## 🗺️ 概念ごとの置き場所

1 つの概念のファイルは、層ごとに次の場所に置く。新しい概念を足す時も、同じ形にする。

| 層 | 置き場所 | 例（テーマ） |
| --- | --- | --- |
| 型と計算 | `Core/Concepts/<概念>/` | `Theme`・`ThemePalette+Semantic` |
| 表の行 | `Store/Records/Rows/` | `Wallet+Record` |
| 読み出しの型 | `Core/Concepts/<概念>/` | `StampBook`（スタンプ） |
| 読み出し | `Store/Queries/Methods/` | `AppDatabase+ThemeQuery` |
| 書き込み | `Store/Writes/Methods/` | `AppDatabase+Theme` |
| 見た目の部品 | `DesignSystem/` の種類か題材のフォルダ | `DesignSystem/Theme/` |
| 画面のモデル | `FeatureModels/Screens/<画面>/` | `Settings/Themes/` |
| 画面 | `Features/Screens/<画面>/` | `Settings/Themes/`・`Settings/ThemeStyle/` |
| 複数の画面のモデルの部品 | `FeatureModels/Shared/<役割>/` | |
| 複数の画面の部品 | `Features/Shared/<役割>/` | |
| OS の枠組みへの橋 | `AppFeature/Bridge/` の `<型>+<枠組み>` | `ProStore+StoreKit`・`SyncAccount+CloudKit` |

お知らせの版の中身（`WhatsNewRelease`）は、`Features` に置く。使い方のコマの種類（`WhatsNewScene.Kind`）を持ち、その種類は画面の部品の中にあるからである。モデル（`WhatsNewModel`）は版の番号だけを受け取り、ほかのモデルと同じ `FeatureModels` に置く。

同期は、層の間にもう 1 段を持つ。

| 層 | 置き場所 |
| --- | --- |
| 同期の状態と、共有している口座の型 | `Core/Concepts/Sync/` |
| 送る行の記録と、受け取った行の書き込み | `Store/Sync/` |
| CKSyncEngine で送り受けする | `Sync/` |
| 画面のモデルと、iCloud のアカウント（`SyncAccount`）と参加者の型 | `FeatureModels/Screens/Settings/Sync/` |
| 画面 | `Features/Screens/Settings/Sync/` |
| CloudKit から iCloud のアカウントと参加者を読む | `AppFeature/Bridge/` |

## 🧪 テストの名前

テストのファイルと型の名前は、`rules/swift-test.md` の「テストの名前」に従う。

`StoreTests/Sync/` は、次の子フォルダに分ける。

| 子フォルダ | 入れるテスト |
| --- | --- |
| `Share/` | `SyncShare` で始まる、財布の共有 |
| `Change/` | それ以外の、送る行の記録と受け取った行の書き込み |
