# ファイルの分け方

> [!NOTE]
> 1 つのファイルに何を置き、いつ分けるかと、一覧で並ぶ順、Kotlin での分け方が分かる。
> 名前の決まりと置き場所は [architecture-naming](architecture-naming.md) にある。

## 📂 分けてよい形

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
