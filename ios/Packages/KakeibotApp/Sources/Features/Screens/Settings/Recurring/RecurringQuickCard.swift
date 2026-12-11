import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct RecurringQuickCard: View {
    let model: RecurringEditModel
    let onOpen: (RecurringEditSheet.Panel) -> Void

    var body: some View {
        SettingsFormCard {
            SettingsFormSection("金額") {
                SettingsAmountButton(
                    amount: model.output.amount,
                    text: model.output.isCardBill ? "カードの利用分" : nil,
                    isEmpty: !model.output.isCardBill && model.output.amount == 0
                ) {
                    onOpen(model.output.isCardBill ? .closing : .amount)
                }
            }

            if model.state.fields.type != .transfer {
                SettingsFormSection("カテゴリ") {
                    categoryGrid
                }
            }

            SettingsFormSection(
                model.output.walletTitle,
                value: model.output.selectedWallet?.name,
                valueIcon: model.output.selectedWallet.flatMap(model.output.icon(for:))
            ) {
                walletGrid
            }

            if model.state.fields.type == .transfer {
                SettingsFormSection(
                    RecurringEditModel.destinationTitle,
                    value: model.output.selectedDestination?.name,
                    valueIcon: model.output.selectedDestination.flatMap(model.output.icon(for:))
                ) {
                    destinationGrid
                }
            }

            schedule
        }
    }
}

private extension RecurringQuickCard {
    var categoryGrid: some View {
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
                model.select(category: category.id)
            }
        }
    }

    var walletGrid: some View {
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
                    dates: model.output.billDates
                )
            }
        }
    }

    var destinationGrid: some View {
        SettingsPagedGrid(
            items: model.output.wallets,
            selected: model.state.fields.toWalletId,
            columns: 2,
            rows: 3,
            spacing: Spacing.s
        ) { wallet in
            SettingsWalletTile(
                wallet: wallet,
                icon: model.output.icon(for: wallet),
                isSelected: model.state.fields.toWalletId == wallet.id
            ) {
                model.selectDestination(wallet.id)
            }
        }
    }

    var schedule: some View {
        VStack(spacing: Spacing.m) {
            scheduleHeader

            if model.state.fields.schedule.isOpen {
                scheduleChooser
                    .transition(.opacity)
            }
        }
    }

    var scheduleHeader: some View {
        Button {
            withAnimation(.snappy) {
                model.toggleSchedule()
            }
        } label: {
            HStack(alignment: .firstTextBaseline) {
                SettingsSectionTitle("繰り返し")
                    .layoutPriority(1)

                Spacer(minLength: 8)

                HStack(spacing: Spacing.xs) {
                    Text(RecurringText.schedule(
                        model.state.fields.schedule.frequency,
                        month: model.state.fields.schedule.month,
                        day: model.state.fields.schedule.day
                    ))
                    .textFont(.footnote)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                    Image(systemName: "chevron.down")
                        .sansFont(.footnote)
                        .rotationEffect(.degrees(model.state.fields.schedule.isOpen ? 180 : 0))
                }
                .foregroundStyle(Palette.accentStrong)
                .padding(.trailing, Spacing.s)
            }
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    var scheduleChooser: some View {
        VStack(spacing: Spacing.m) {
            CapsulePicker(
                selection: Bindable(model.state).fields.schedule.frequency,
                options: Self.frequencyOptions
            )

            if model.state.fields.schedule.frequency == .yearly {
                LazyVGrid(columns: Self.monthColumns, spacing: Spacing.s) {
                    ForEach(1...12, id: \.self) { month in
                        SettingsChoice(
                            "\(month) 月",
                            isSelected: model.state.fields.schedule.month == month
                        ) {
                            model.state.fields.schedule.month = month
                        }
                    }
                }
                .transition(.opacity)
            }

            MonthStartDayGrid(selection: scheduleDay) { day in
                model.state.fields.schedule.day = day.day
            }
        }
        .animation(.snappy, value: model.state.fields.schedule.frequency)
    }
}

private extension RecurringQuickCard {
    static let frequencyOptions: [CapsulePicker<Recurring.Frequency>.Option] = [
        .init("毎月", value: .monthly),
        .init("毎年", value: .yearly)
    ]

    static let monthColumns = Array(
        repeating: GridItem(
            .flexible(),
            spacing: Spacing.s
        ),
        count: 4
    )

    var scheduleDay: MonthStartDay {
        MonthStartDay(model.state.fields.schedule.day) ?? .first
    }
}
