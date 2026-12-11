import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension WalletEditSheet {
    var valuationItems: [SettingsRowList<Panel>.Item] {
        let isEntering = model.state.presented.panel.isShowing(.valuation)
        let amount = isEntering ? model.state.submodels.valuation.amount : model.input.balance

        return [
            .init(
                panel: .valuation,
                systemImage: "chart.line.uptrend.xyaxis",
                title: "今の評価額",
                value: Yen.text(amount),
                isEmpty: false,
                isAmount: true
            )
        ]
    }

    var valuationField: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SettingsRowList(items: valuationItems) { panel in
                open(panel)
            }

            SettingsNote("値動きの分は、収入や支出に入れず、残高だけを合わせます。")

            if !model.input.valuations.isEmpty {
                valuationHistory
            }
        }
    }

    var valuationHistory: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SettingsSectionTitle("これまでの評価額")
                .padding(.top, Spacing.m)

            ForEach(model.input.valuations) { valuation in
                SwipeRow(
                    id: valuation.id,
                    openId: Bindable(model.state).presented.openValuation.item
                ) {
                    model.state.presented.openValuation.closeAll()
                } onAction: {
                    model.perform {
                        await $0.deleteValuation(valuation.id)
                    }
                } content: {
                    valuationRow(valuation)
                }
            }

            SettingsNote("横に払うと消せます。\n消すと、前の評価額から数え直します。")
        }
    }

    func valuationRow(_ valuation: Valuation) -> some View {
        let date = valuation.date

        return HStack {
            Text("\(String(date.year))/\(date.monthDayText)")
                .textFont(.subheadline)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)

            Spacer(minLength: 8)

            AmountText(valuation.amount, font: .size(.callout), color: Palette.accentStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .padding(.horizontal, Spacing.l)
        .frame(height: 48)
        .card(cornerRadius: Radius.l)
    }

    func openValuation() {
        focus = nil
        model.startValuation()
        show(.valuation)
    }

    func closeValuation() {
        show(nil)
    }

    func saveValuation() {
        model.perform {
            await $0.saveValuation()
        }
    }
}
