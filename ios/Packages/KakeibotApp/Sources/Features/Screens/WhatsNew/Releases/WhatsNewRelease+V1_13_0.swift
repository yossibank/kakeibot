import FeatureModels

extension WhatsNewRelease {
    static let v1_13_0 = WhatsNewRelease(
        version: "1.13.0",
        month: "2026年12月",
        features: [
            Feature(
                systemImage: "rectangle.grid.1x2",
                title: "ホームの新しいカード",
                shortTitle: "ホーム",
                lead: "資産と振り返りの要点を、ホームでも見られます",
                points: [
                    "ごほうび貯金・口座の残高・今月の内訳・今週の支出の 4 枚を足しました",
                    "縮めたカードを見ながら、好きな順に並べられます"
                ],
                steps: [
                    Step(scene: .home(.row), caption: "「ホームに出すもの」を開く"),
                    Step(scene: .home(.add), caption: "カードを出す"),
                    Step(scene: .home(.reorder), caption: "並べ替える")
                ],
                action: .setup(.homeSections),
                actionTitle: "ホームに出すものを開く"
            ),
            Feature(
                systemImage: "envelope",
                title: "アプリから問い合わせ",
                shortTitle: "問い合わせ",
                lead: "ご意見やご質問を、アプリの中で書いて送れます",
                points: [
                    "機能の要望と、質問・不具合で入口を分けました",
                    "返信が欲しい時だけ、メールアドレスを書けます"
                ],
                steps: [
                    Step(scene: .contact(.settings), caption: "設定を開く"),
                    Step(scene: .contact(.choose), caption: "入口を選ぶ"),
                    Step(scene: .contact(.send), caption: "書いて送る")
                ],
                action: nil,
                actionTitle: ""
            ),
            Feature(
                systemImage: "sparkle",
                title: "新着の印",
                shortTitle: "新着",
                lead: "保存した記録が、記録のタブでひと目で分かります",
                points: [
                    "アイコンを輪で囲み、「NEW」の札を付けます",
                    "記録のタブから離れると消えます"
                ],
                steps: [
                    Step(scene: .entry(.slip), caption: "記録する"),
                    Step(scene: .fresh(.tab), caption: "記録のタブを開く"),
                    Step(scene: .fresh(.badge), caption: "NEW を見る")
                ],
                action: .entry,
                actionTitle: "記録する"
            )
        ]
    )
}
