import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct EntryRecentTransfers: View {
    let model: EntryModel
    let transfers: [Entry]
    let onUse: (Entry) -> Void

    var body: some View {
        EntryRecentRow(title: "最近の振替") {
            EntryRecentLine {
                ForEach(transfers) { transfer in
                    EntryRecentCard(
                        title: model.output.payment.wallet(transfer.walletId)?.name ?? "",
                        amount: transfer.amount,
                        detail: destination(transfer),
                        isPinned: false,
                        onUse: {
                            onUse(transfer)
                        },
                        mark: {
                            IconTile(sourceIcon(transfer), size: 32)
                        }
                    )
                }
            }
        }
    }
}

private extension EntryRecentTransfers {
    func destination(_ transfer: Entry) -> String {
        let name = model.output.payment.wallet(transfer.toWalletId)?.name ?? ""
        return "→ \(name)"
    }

    func sourceIcon(_ transfer: Entry) -> Icon? {
        model.output.payment.wallet(transfer.walletId).flatMap(model.output.payment.icon(for:))
    }
}
