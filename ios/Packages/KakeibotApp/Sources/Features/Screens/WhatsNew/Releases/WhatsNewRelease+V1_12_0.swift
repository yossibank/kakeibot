import FeatureModels

extension WhatsNewRelease {
    static let v1_12_0 = WhatsNewRelease(
        version: "1.12.0",
        month: "2026年12月",
        features: [
            Feature(
                systemImage: "sparkles",
                title: "1 年のまとめ",
                shortTitle: "まとめ",
                lead: "記録を続けた 1 年を、1 枚で見返せます",
                points: [
                    "続くほど色が濃くなり、いちばん続いた期間が光ります",
                    "金額の無い画像にして、共有や保存ができます"
                ],
                steps: [
                    Step(scene: .period(.year), caption: "年を選んで帯を押す"),
                    Step(scene: .year(.pattern), caption: "続いた日を見る"),
                    Step(scene: .year(.share), caption: "画像で共有する")
                ],
                action: .review,
                actionTitle: "振り返りを見る"
            ),
            Feature(
                systemImage: "calendar",
                title: "カレンダーのウィジェット",
                shortTitle: "ウィジェット",
                lead: "多く使った日が、ホーム画面でひと目で分かります",
                points: [
                    "支出の多い日ほど濃い色で出します",
                    "大きさは小・中・大から選べます"
                ],
                note: "中と大は、Pro で使えます",
                steps: [
                    Step(scene: .calendar(.home), caption: "ホーム画面を長押し"),
                    Step(scene: .calendar(.sizes), caption: "大きさを選ぶ"),
                    Step(scene: .calendar(.heat), caption: "濃い日を見る")
                ],
                action: nil,
                actionTitle: ""
            ),
            Feature(
                systemImage: "chart.bar",
                title: "去年の同じ月と比べる",
                shortTitle: "去年",
                lead: "去年より増えたか減ったかが分かります",
                points: [
                    "途中の月は、去年の同じ日数までと比べます",
                    "差の大きいカテゴリを 3 つ出します"
                ],
                note: "カテゴリごとの比べは、Pro で使えます",
                steps: [
                    Step(scene: .period(.month), caption: "月の振り返りを開く"),
                    Step(scene: .lastYear(.total), caption: "合計の差を見る"),
                    Step(scene: .lastYear(.categories), caption: "差の大きいカテゴリを見る")
                ],
                action: .review,
                actionTitle: "振り返りを見る"
            )
        ]
    )
}
