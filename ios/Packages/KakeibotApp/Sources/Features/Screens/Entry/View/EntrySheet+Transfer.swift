import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntrySheet {
    var transferArea: some View {
        VStack(spacing: Spacing.m) {
            EntryTransferPanel(model: model) { role in
                show(.wallet(role))
            }

            transferExtras
        }
    }

    var transferExtras: some View {
        VStack(spacing: Spacing.m) {
            EntryRouteRow(model: model) { route in
                withAnimation(.snappy) {
                    model.applyRoute(route)
                }
            }

            if model.output.payment.recentTransfers.isEmpty {
                Text("チャージ・カードの支払い・口座のあいだの移動")
                    .textFont(.caption2)
                    .foregroundStyle(Palette.subtext)
            }

            EntryLiveSlot {
                if let remaining = model.output.loanRemaining,
                   remaining != model.output.amount {
                    payOffButton(remaining)
                }
            }
        }
    }
}

private extension EntrySheet {
    func payOffButton(_ remaining: Int) -> some View {
        ChipButton(
            "残り \(Yen.text(remaining)) をまとめて返す",
            systemImage: "checkmark.seal",
            size: .large
        ) {
            withAnimation(.snappy) {
                model.payOffLoan()
            }
        }
        .transition(.opacity)
    }
}
