import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct TemplateQuickCard: View {
    let model: TemplateEditModel
    let onOpen: (TemplateEditSheet.Panel) -> Void

    var body: some View {
        SettingsFormCard {
            SettingsFormSection("金額") {
                VStack(alignment: .leading, spacing: Spacing.s) {
                    SettingsAmountButton(
                        amount: model.output.amount ?? 0,
                        text: model.output.amount == nil ? "毎回入れる" : nil,
                        isEmpty: (model.output.amount ?? 0) == 0
                    ) {
                        onOpen(.amount)
                    }

                    SettingsNote("金額を空にすると、使うときに入れられます。")
                }
            }

            SettingsFormSection("カテゴリ") {
                SettingsPagedGrid(
                    items: model.output.categories,
                    selected: model.state.fields.categoryId,
                    columns: 5,
                    rows: 2,
                    spacing: Spacing.xs
                ) { category in
                    SettingsCategoryTile(
                        category: category,
                        icon: model.output.icon(for: category),
                        isSelected: model.state.fields.categoryId == category.id
                    ) {
                        model.setCategory(category.id)
                    }
                }
            }

            walletSection
        }
    }
}

private extension TemplateQuickCard {
    var walletSection: some View {
        SettingsFormSection(
            model.output.walletTitle,
            value: model.output.selectedWallet?.name,
            valueIcon: model.output.selectedWallet.flatMap(model.output.icon(for:))
        ) {
            VStack(alignment: .leading, spacing: Spacing.m) {
                SettingsPagedGrid(
                    items: model.output.wallets,
                    selected: model.state.fields.walletId,
                    columns: 2,
                    rows: 3,
                    spacing: Spacing.s
                ) { wallet in
                    SettingsWalletTile(
                        wallet: wallet,
                        icon: model.output.icon(for: wallet),
                        isSelected: model.state.fields.walletId == wallet.id
                    ) {
                        model.setWallet(wallet.id)
                    }
                }

                if model.output.billRecurring != nil {
                    SettingsBillShiftPicker(
                        shift: Bindable(model.state).fields.billShift,
                        dates: []
                    )
                }
            }
        }
    }
}
