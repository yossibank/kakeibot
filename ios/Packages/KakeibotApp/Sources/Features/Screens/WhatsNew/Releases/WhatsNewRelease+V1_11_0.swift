import FeatureModels

extension WhatsNewRelease {
    static let v1_11_0 = WhatsNewRelease(
        version: "1.11.0",
        month: "2026年12月",
        features: [
            Feature(
                systemImage: "receipt",
                title: "品目の入力を新しく",
                shortTitle: "品目",
                lead: "レシートを見ながら、品目を続けて入れられます",
                points: [
                    "キーボードの上の入力台で、品名と金額を続けて入れます",
                    "入力中もレシートが動かず、合計と点数を確かめられます",
                    "最初に店名を入れてから、品目に進みます"
                ],
                steps: [
                    Step(scene: .dock(.store), caption: "店名を入れる"),
                    Step(scene: .dock(.dock), caption: "品名と金額を入れる"),
                    Step(scene: .dock(.receipt), caption: "レシートで確かめる")
                ],
                action: .entry,
                actionTitle: "記録する"
            ),
            Feature(
                systemImage: "repeat",
                title: "予定の固定費を 1 枚に",
                shortTitle: "予定",
                lead: "予定が多い月でも、今日の記録が見やすくなりました",
                points: [
                    "明日以降の固定費を、開け閉めできる 1 枚のカードにまとめました",
                    "まだ記録になっていない固定費は、点線で見分けられます",
                    "カードの引き落とし額に、予定の固定費も数えるようにしました"
                ],
                steps: [
                    Step(scene: .upcoming(.card), caption: "カードを押す"),
                    Step(scene: .upcoming(.opened), caption: "明日からの予定を見る"),
                    Step(scene: .upcoming(.today), caption: "今日の記録はすぐ下に")
                ],
                action: .records,
                actionTitle: "記録を開く"
            )
        ]
    )
}
