# パッケージの構成

> [!NOTE]
> 2 つのパッケージの依存の向きと、KakeibotKit のフォルダの木と中身が分かる。
> KakeibotApp のフォルダの木と中身は [architecture-packages-app](architecture-packages-app.md) にある。
> 全体の構成は [architecture](architecture.md)、名前の決まりは [architecture-naming](architecture-naming.md) にある。

## 📦 パッケージ

2 つのパッケージの中身は、次のとおりである。共通の形に無い `Store/Snapshot/`・`Store/Sync/`・`Sync`・`TestSupport` を足している。画面のモデルは、`Features` から `FeatureModels` に分けている。

Android も同じ分け方で、画面のモデルを `:featuremodels` に置く。中身は [architecture-android-app](architecture-android-app.md) にある。

依存の向きは、共通の形に次の 3 本を足したものである。

- `AppFeature --> Sync --> Store`
- `AppFeature・Features --> FeatureModels`
- `AppFeatureTests・FeaturesTests --> TestSupport`

`Features` は `Store` に依存しない。DB は `ScreenParts` に包んで受け取り、`FeatureModels` のモデルだけが開く。

`FeatureModels` は `DesignSystem` に依存しない。`Package.swift` の依存に書かないので、ビルドで止まる。

| 物 | 置き場所 |
| --- | --- |
| 選択肢・色・寸法などの見た目の型 | モデルは持たない。`Weekday` のような値と文言を返す |
| 部品に渡す値（`CapsulePicker.Option` など） | `Features` が、モデルの値から組む |
| モデルとウィジェットで共に使う文言（予算の残り・曜日の短い名前・月の題） | Core |

`Store` の外には、GRDB の型を見せない。

- `AppDatabase` の `writer` と、DB を受け取る `init` は Store の中だけが使う。ほかのパッケージのテストは `@testable import Store` で読む。
- 並べ替えと非表示は、`Sortable`・`Hidable`・`Archivable` で頼む。書く側の決まりは、同じ頭の `…Record` である。
- アイコン付きの保存は、下書きの型ごとの `AppDatabase.save(_:editing:at:)` で頼む。
- 行と下書きの決まり（`SortableRecord`・`IconBackedDraft` など）は、Store の中だけで使う。
- `StoreRecord` と、列の値の `DatabaseValueConvertible` の適合は public に残る。GRDB への適合は外からも見えるので、満たす関数も public になる。

Core の行の型（`Entry`・`Wallet` など）は、GRDB を知らない。Store が `<型>+Record` で `StoreRecord` に適合させ、表の 1 行として読み書きする。列の名前は、プロパティの名前を snake_case にしたものである。

そのため、Core のプロパティの名前を変えると、表と合わなくなる。StoreTests の `RecordColumnTests` が、見本の行の列と表の列を比べて止める。

`Entry` だけは、`Codable` を通さずに `init(row:)` で行から直接作る。表に列を足したら、`init(row:)` にも足す。

名前を変える時は、列の名前を保つ。`CodingKeys` の rawValue に、元のプロパティの名前（camelCase）を書く。

同期は表の列をそのまま送るので、表と合えば同期も合う。

`Features` と `AppFeature` には `MemberImportVisibility` を付ける。import していないモジュールの関数は呼べない。`import Store` が `AppModel` の 5 ファイルだけなのは、`make verify` が確かめる。

テストのターゲットを除いた依存は、次の図のとおりである。

```mermaid
flowchart TD
    subgraph app["KakeibotApp"]
        AppFeature --> Features
        AppFeature --> FeatureModels
        Features --> FeatureModels
        AppFeature --> Notifications
        AppFeature --> Sync
        AppFeature --> DesignSystem
        AppWidget --> Notifications
        AppWidget --> DesignSystem
        Features --> DesignSystem
    end
    subgraph kit["KakeibotKit"]
        Store --> Core
    end
    AppFeature --> Store
    AppWidget --> Store
    FeatureModels --> Store
    Sync --> Store
    Sync --> Core
    AppFeature --> Core
    AppWidget --> Core
    Features --> Core
    FeatureModels --> Core
    Notifications --> Core
    DesignSystem --> Core
    Store --> GRDB
```

### KakeibotKit

KakeibotKit のフォルダは、次の木のとおりである。

```text
KakeibotKit/
├── Sources/
│   ├── Core/
│   │   ├── Concepts/
│   │   │   ├── App/
│   │   │   ├── Budget/
│   │   │   ├── Category/
│   │   │   ├── Contact/
│   │   │   ├── Date/
│   │   │   ├── Entry/
│   │   │   ├── Export/V1/
│   │   │   ├── Icon/
│   │   │   ├── Notification/
│   │   │   ├── Receipt/
│   │   │   ├── Recurring/
│   │   │   ├── Review/
│   │   │   ├── Reward/
│   │   │   ├── Setting/
│   │   │   ├── Sync/
│   │   │   ├── Theme/
│   │   │   ├── Voice/
│   │   │   └── Wallet/
│   │   └── Shared/
│   └── Store/
│       ├── Database/
│       ├── Migrations/
│       ├── Queries/
│       │   ├── Methods/
│       │   └── Types/
│       ├── Records/
│       │   ├── Protocols/
│       │   ├── Rows/
│       │   ├── SettingKeys/
│       │   └── Values/
│       ├── Snapshot/
│       ├── Sync/
│       │   ├── Methods/
│       │   └── Types/
│       └── Writes/
│           ├── Methods/
│           └── Types/
└── Tests/
```

フォルダごとの中身は、次のとおり。

| フォルダ | 中身 |
| --- | --- |
| `Concepts/App/` | アプリの版 |
| `Concepts/Budget/` | 予算と消化 |
| `Concepts/Category/` | 記録のカテゴリとタグ |
| `Concepts/Contact/` | ご意見・ご質問の種類と選択肢、送る本文の組み立て、Google フォームに送る形 |
| `Concepts/Date/` | LocalDate と期間の区切り、祝日と休日のずらし、曜日の短い名前と月の題 |
| `Concepts/Entry/` | 記録と品目、金額の電卓、日ごとのまとめ |
| `Concepts/Export/V1/` | 書き出しの形 |
| `Concepts/Icon/` | アイコンとスタンプ |
| `Concepts/Notification/` | 予約されているべき通知の計算と行き先 |
| `Concepts/Receipt/` | 文字の断片をレシートの行にまとめ、行かモデルが答えた行の役割から品目・合計・日付・店名を組み立てる決まり。人が直した品名 |
| `Concepts/Recurring/` | 固定費と記録漏れの後追い |
| `Concepts/Review/` | 振り返りの範囲と集計 |
| `Concepts/Reward/` | ごほうびと貯金箱 |
| `Concepts/Setting/` | 設定の値 |
| `Concepts/Sync/` | 同期の状態とまとめ、共有している口座と誘われた口座 |
| `Concepts/Theme/` | テーマの色・書体・形 |
| `Concepts/Voice/` | 話した文から金額・日付・カテゴリ・口座・メモを読む決まり |
| `Concepts/Wallet/` | 財布と残高 |
| `Core/Concepts/` の読み出しの型 | DB から読んだ値をまとめた型（`EntryList`・`MonthOverview` など）。DB を知らないので、画面も使う |
| `Core/Shared/` | 概念をまたいで使う型。型付きの ID・割合・金額の表記、下書きの決まりと問題、文字の前後の空白を除く拡張、行の詳しさを `・` でつなぐ拡張 |
| 同じフォルダの `ProProduct` | Pro の商品の ID。アプリとウィジェットが使う |
| 同じフォルダの `Deletion` | 取り消しに使う削除の値。中の行は、Kit の中だけが読む |
| 同じフォルダの `NamedIconDraft` | 名前とアイコンを持つ下書き。カテゴリと口座の下書きが適合する |
| `Store/Queries/`・`Store/Sync/`・`Store/Writes/` | `Methods/` に `AppDatabase+*.swift` の拡張、`Types/` にそれ以外の型を置く |
| `Store/Queries/Methods/`・`Store/Writes/Methods/` | 読み出しは `AppDatabase+<型>Query`、書き込みは `AppDatabase+<Core の型>` にする |
| `Store/Records/` | 表の行・設定のキー・列の値の適合。`Protocols/` に並べ替え・非表示・アイコン付きの行の決まりを置く |
| `Store/Records/Rows/` | ほかの決まりにも従う行の `<型>+Record`。表の名前だけの行は `StoreRecord.swift` にまとめる |
| `Store/Writes/Types/` | アイコン付きの下書きの適合は、決まりの `IconBackedDraft.swift` にまとめる |
| `Store/Migrations/` | `MigrationV<3 桁の通し番号>.swift`。欠番は 14。同期のトリガーを作る固定の SQL は `MigrationSyncTriggers.swift` |
| `Store/Database/` | 最初の財布とカテゴリも作る。止める通知は AppFeature が送る |
| `Store/Snapshot/` | 書き出し用の全データの読み出し、読み込み用の全置き換え |
| `Store/Sync/` | 同期で送る行の記録と、受け取った行の書き込み |
| `Store/Writes/` | ウィジェットからの記録と取り消しも含む。並べ替え・非表示・アイコン付きの保存の共通の関数は `Methods/` に、その下書きの決まりは `Types/` に置く |

### KakeibotApp

KakeibotApp のフォルダの木と中身は、[architecture-packages-app](architecture-packages-app.md) にある。
