import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct AssetsRefundSheet: View {
    @State private var model: AssetsRefundModel

    init(model: AssetsRefundModel) {
        _model = State(initialValue: model)
    }

    var body: some View {
        FittedSheet {
            content
        }
        .errorBanner(model.state.notices.error)
        .editSheet(model.flow)
    }
}

extension AssetsRefundSheet {
    var content: some View {
        VStack(spacing: Spacing.xl) {
            VStack(spacing: Spacing.xs) {
                SheetTitle("受け取りましたか")

                AmountText(
                    model.output.amount,
                    font: .size(.largeTitle, weight: .bold),
                    color: Palette.accentStrong
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)

                Text(model.input.row.title)
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
                    .lineLimit(1)
            }

            walletSection

            dateSection

            VStack(spacing: Spacing.s) {
                PrimaryButton("受け取った") {
                    model.flow.save()
                }
                .disabled(!model.flow.output.canSave)

                Text(model.output.problem ?? "口座の残高だけが増えます。収入には数えません。")
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

private extension AssetsRefundSheet {
    var walletSection: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SectionTitle("入れる口座")

            ScrollView(.horizontal) {
                HStack(spacing: Spacing.s) {
                    ForEach(model.input.wallets) { wallet in
                        ChipButton(
                            wallet.name,
                            isSelected: model.state.fields.walletId == wallet.id
                        ) {
                            model.state.fields.walletId = wallet.id
                        }
                    }
                }
                .padding(.vertical, 1)
            }
            .scrollIndicators(.hidden)
            .sideFade(edges: .trailing)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .haptic(.selection, trigger: model.state.fields.walletId)
    }

    var dateSection: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SectionTitle("受け取った日")

            MonthCalendar(
                selection: Bindable(model.state).fields.date,
                today: model.input.today,
                isCompact: true
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
