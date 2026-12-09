import DesignSystem
import FeatureModels
import SwiftUI

public struct ProView: View {
    @State private var model: ProPurchaseModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.isPro) private var isPro

    private let onUnlock: () -> Void

    public init(
        model: ProPurchaseModel,
        onUnlock: @escaping () -> Void = {}
    ) {
        _model = State(initialValue: model)

        self.onUnlock = onUnlock
    }

    public var body: some View {
        VStack(spacing: Spacing.l) {
            SettingsBackHeader("Pro")

            ScrollView {
                VStack(spacing: Spacing.xl) {
                    ProHeroCard(price: model.input.price)

                    ForEach(ProFeature.all) { feature in
                        ProFeatureCard(feature: feature)
                    }

                    ProComparisonSection()
                }
                .padding(.vertical, Spacing.s)
            }
            .contentMargins(.horizontal, SettingsSpacing.side, for: .scrollContent)
            .padding(.horizontal, -SettingsSpacing.side)
            .scrollIndicators(.hidden)

            purchaseBar
        }
        .padding(.horizontal, SettingsSpacing.side)
        .padding(.top, SettingsSpacing.top)
        .padding(.bottom, Spacing.s)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .errorBanner(model.state.notices.error)
        .backdrop()
        .toolbar(.hidden, for: .navigationBar)
        .interactiveDismissDisabled(model.output.isWorking)
        .onOutcome(model.state.outcome) { _ in
            finish()
        }
        .task {
            await model.load()
        }
    }
}

private extension ProView {
    @ViewBuilder
    var purchaseBar: some View {
        if isPro {
            Label("購入済みです。Pro の機能をすべて使えます", systemImage: "checkmark.seal.fill")
                .textFont(.footnote)
                .foregroundStyle(Palette.accentStrong)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 48)
        } else {
            VStack(spacing: Spacing.xs) {
                Button {
                    purchase()
                } label: {
                    workLabel(
                        model.output.purchaseTitle,
                        work: .purchase,
                        tint: Palette.backgroundBottom
                    )
                    .textFont(.subheadline, weight: .bold)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .goldBackground()
                }
                .buttonStyle(.plain)
                .opacity(opacity(of: .purchase))

                Button {
                    restore()
                } label: {
                    workLabel(
                        "購入を復元",
                        work: .restore,
                        tint: Palette.subtext
                    )
                    .textFont(.footnote)
                    .foregroundStyle(Palette.subtext)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .opacity(opacity(of: .restore))
            }
            .allowsHitTesting(!model.output.isWorking)
        }
    }

    func workLabel(
        _ title: String,
        work: ProPurchaseModel.Work,
        tint: Color
    ) -> some View {
        let isWorking = model.state.task.isRunning(work)

        return ZStack {
            Text(title)
                .opacity(isWorking ? 0 : 1)

            HStack(spacing: Spacing.s) {
                ProgressView()
                    .controlSize(.small)
                    .tint(tint)

                Text(work.title)
            }
            .opacity(isWorking ? 1 : 0)
        }
    }
}

private extension ProView {
    func opacity(of work: ProPurchaseModel.Work) -> Double {
        model.output.isWorking && !model.state.task.isRunning(work)
            ? 0.4
            : 1
    }

    func purchase() {
        model.perform {
            await $0.purchase()
        }
    }

    func restore() {
        model.perform {
            await $0.restore()
        }
    }

    func finish() {
        dismiss()
        onUnlock()
    }
}

#Preview {
    NavigationStack {
        ProView(model: ProPurchaseModel(store: .unavailable))
    }
}
