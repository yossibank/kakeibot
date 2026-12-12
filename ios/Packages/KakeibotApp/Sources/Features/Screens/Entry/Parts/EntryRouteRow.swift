import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct EntryRouteRow: View {
    let model: EntryModel
    let onUse: (EntryPaymentModel.TransferRoute) -> Void

    var body: some View {
        let routes = model.output.payment.frequentRoutes

        ScrollView(.horizontal) {
            HStack(spacing: Spacing.s) {
                ForEach(routes, id: \.self) { route in
                    button(route)
                }
            }
            .fixedSize()
            .padding(.vertical, 1)
        }
        .scrollIndicators(.hidden)
        .sharesTextScale(id: routes)
    }
}

private extension EntryRouteRow {
    func button(_ route: EntryPaymentModel.TransferRoute) -> some View {
        let isApplied = model.state.payment.walletId == route.walletId && model.state.payment
            .toWalletId == route.toWalletId
        let source = model.output.payment.wallet(route.walletId)?.name ?? ""
        let destination = model.output.payment.wallet(route.toWalletId)?.name ?? ""

        return ChipButton(isSelected: isApplied) {
            onUse(route)
        } content: {
            HStack(spacing: Spacing.xs) {
                Text(source)
                    .sharedTextScale()

                Image(systemName: "arrow.right")
                    .sansFont(.caption2, weight: .semibold)
                    .foregroundStyle(Palette.accent)

                Text(destination)
                    .sharedTextScale()
            }
        }
    }
}
