import DesignSystem
import FeatureModels
import SwiftUI

struct ProOfferCard: View {
    @State var model: ProPurchaseModel

    let feature: String
    let onUnlock: () -> Void
    let onLearnMore: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: Spacing.l) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                ProMark()

                Text("\(feature)は Pro で使えます")
                    .textFont(.subheadline, weight: .bold)
                    .foregroundStyle(Palette.text)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)
            }

            CardButton(model.output.purchaseTitle, style: .filled) {
                purchase()
            }
            .disabled(model.output.isWorking)

            HStack(spacing: Spacing.m) {
                CardButton("Pro について", style: .outlined(Palette.accent), action: onLearnMore)
                CardButton("あとで", style: .outlined(Palette.subtext), action: onCancel)
            }
        }
        .padding(Spacing.l)
        .floatingCard()
        .errorBanner(model.state.notices.error)
        .onOutcome(model.state.outcome) { _ in
            onUnlock()
        }
        .task {
            await model.load()
        }
    }
}

private extension ProOfferCard {
    func purchase() {
        model.perform {
            await $0.purchase()
        }
    }
}

#Preview {
    ProOfferCard(
        model: ProPurchaseModel(store: .unavailable),
        feature: "手書きの字体",
        onUnlock: {},
        onLearnMore: {},
        onCancel: {}
    )
    .padding()
    .background(Palette.background)
}
