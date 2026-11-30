import Core
import Foundation
import Observation
import Store

public extension SettingsMenuResetModel {
    @MainActor
    final class Output {
        let input: Input

        init(input: Input) {
            self.input = input
        }
    }
}

public extension SettingsMenuResetModel.Output {
    func message(isSyncing: Bool) -> String {
        let amount = input.count.formatted(.number)
        var text = "記録・評価額・スタンプなど\(amount)件を削除します。口座・カテゴリ・設定は残ります。元に戻せません。"

        if isSyncing {
            text += "ほかの端末からも消えます。"
        }

        if input.hasSharedWallets {
            text += "共有中の口座の記録は残ります。"
        }

        return text
    }
}
