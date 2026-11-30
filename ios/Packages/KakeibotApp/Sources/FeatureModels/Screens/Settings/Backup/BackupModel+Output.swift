import Core
import Foundation
import Observation
import Store

public extension BackupModel {
    @MainActor
    final class Output {
        let state: State

        init(state: State) {
            self.state = state
        }
    }
}

public extension BackupModel.Output {
    var pendingSummary: String? {
        guard let pending = state.presented.pending else {
            return nil
        }

        let data = pending.data
        let date = BackupModel.dayText(pending.exportedAt)
        let counts = "記録 \(data.entries.count) 件・口座 \(data.wallets.count) 件"

        return "\(date) に書き出した\(counts)に置き換えます。いまのデータは退避するので、読み込んだ後もこの画面から戻せます"
    }

    func previousTitle(of item: BackupModel.Previous) -> String {
        let text = BackupModel.dayTimeText(item.date)
        return "\(text) の退避に戻す"
    }
}
