import DesignSystem
import FeatureModels
import SwiftUI

struct HomeSetupCard: View {
    let model: SetupModel
    let onOpen: (SetupItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            CardHeader(
                "あと \(model.output.cardItems.count) つで準備がそろいます",
                onClose: {
                    model.perform {
                        await $0.closeCard()
                    }
                }
            )

            SetupList(model.output.cardItems, model: model, onOpen: onOpen)
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.xs)
        .card()
        .animation(.snappy, value: model.output.cardItems)
    }
}
