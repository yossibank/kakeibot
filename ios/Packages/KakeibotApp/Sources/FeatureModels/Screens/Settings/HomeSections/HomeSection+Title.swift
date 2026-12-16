import Core

public extension HomeSection {
    var title: String {
        switch self {
        case .customize: "自分好みにカスタマイズ"
        case .budget: "予算"
        case .templates: "テンプレート"
        case .recent: "最近の記録"
        case .bills: "これからの引き落とし"
        case .stamps: "押したスタンプ"
        case .rewards: "ごほうび貯金"
        case .wallets: "口座の残高"
        case .breakdown: "今月の内訳"
        case .week: "今週の支出"
        }
    }

    var detail: String {
        switch self {
        case .customize: "テーマやアイコンを選ぶ入口"
        case .budget: "今月あといくら使えるか"
        case .templates: "押すとすぐ記録できる"
        case .recent: "新しい順に \(HomeModel.recentLimit) 件"
        case .bills: "カードの引き落としの予定"
        case .stamps: "今月押したスタンプの数"
        case .rewards: "貯まった額と、目標までの残り"
        case .wallets: "口座ごとの今の残高"
        case .breakdown: "カテゴリごとの支出の割合"
        case .week: "曜日ごとの支出と、今週の合計"
        }
    }
}
