import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct AssetsOutlookSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themeStyle.corner) private var corner
    @Environment(\.themeStyle.rowSpacing) private var rowSpacing

    let model: AssetsModel
    let onOpen: (Entry.ID) -> Void
    let onOpenRecurring: (Recurring.ID) -> Void

    var body: some View {
        FittedSheet {
            content
        }
    }
}

extension AssetsOutlookSheet {
    var content: some View {
        VStack(alignment: .leading, spacing: Spacing.xl) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("今月これからの出入り")
                    .textFont(.subheadline, weight: .semibold)
                    .foregroundStyle(Palette.subtext)

                Text("\(model.output.outlook.end.monthDayText) までの、固定費のこれからの回と、日付が明日以降の記録です。")
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if !model.output.outlook.items.isEmpty {
                itemList
            }

            total

            if !model.output.outlook.later.isEmpty {
                laterList
            }
        }
    }
}

private extension AssetsOutlookSheet {
    var itemList: some View {
        VStack(spacing: 0) {
            ForEach(model.output.outlook.items) { item in
                Button {
                    open(item)
                } label: {
                    row(
                        date: item.date,
                        title: item.title,
                        wallet: item.wallet,
                        change: item.change,
                        balance: item.balance,
                        isRecurring: item.isRecurring
                    )
                }
                .buttonStyle(.plain)
                .overlay(alignment: .top) {
                    if item.id != model.output.outlook.items.first?.id {
                        Hairline()
                    }
                }
            }
        }
        .padding(.horizontal, Spacing.l)
        .card()
        .sharesTextScale(id: model.output.outlook.items)
    }

    var laterList: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("月末より先の予定")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)

            VStack(spacing: 0) {
                ForEach(model.output.outlook.later) { plan in
                    Button {
                        onOpen(plan.id)
                        dismiss()
                    } label: {
                        row(
                            date: plan.date,
                            title: plan.title,
                            wallet: plan.wallet,
                            change: plan.change,
                            balance: nil,
                            isRecurring: false
                        )
                    }
                    .buttonStyle(.plain)
                    .overlay(alignment: .top) {
                        if plan.id != model.output.outlook.later.first?.id {
                            Hairline()
                        }
                    }
                }
            }
            .padding(.horizontal, Spacing.l)
            .card()
            .sharesTextScale(id: model.output.outlook.later)
        }
    }

    var before: some View {
        Text("\(Yen.text(model.output.total)) →")
            .textFont(.caption)
            .monospacedDigit()
            .foregroundStyle(Palette.subtext)
            .fixedSize()
    }

    var after: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
            Text("月末の見込み")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
                .fixedSize()

            AmountText(
                model.output.outlook.total,
                font: .size(.title3, weight: .bold),
                color: Palette.signed(model.output.outlook.total)
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
    }

    var total: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                before

                Spacer(minLength: 8)

                after
                    .fixedSize()
            }

            VStack(alignment: .trailing, spacing: Spacing.xs) {
                before
                    .frame(maxWidth: .infinity, alignment: .leading)

                after
            }
        }
        .padding(.vertical, Spacing.m)
        .padding(.horizontal, Spacing.l)
        .background(
            Palette.faint,
            in: .rect(cornerRadius: corner.radius(Radius.l))
        )
    }

    func row(
        date: LocalDate,
        title: String,
        wallet: String?,
        change: Int,
        balance: Int?,
        isRecurring: Bool
    ) -> some View {
        HStack(spacing: Spacing.m) {
            Text(date.monthDayText)
                .textFont(.caption, weight: .semibold)
                .monospacedDigit()
                .foregroundStyle(Palette.accent)
                .frame(minWidth: 40, alignment: .leading)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                HStack(spacing: Spacing.xs) {
                    if isRecurring {
                        Image(systemName: "repeat")
                            .sansFont(.caption2, weight: .semibold)
                            .foregroundStyle(Palette.accent)
                    }

                    Text(title)
                        .textFont(.subheadline)
                        .foregroundStyle(Palette.text)
                        .sharedTextScale()
                }

                Text(caption(on: date, wallet: wallet))
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.vertical, rowSpacing.padding)

            Spacer(minLength: 8)

            rowAmount(
                change: change,
                balance: balance
            )
            .layoutPriority(1)
        }
        .frame(minHeight: rowSpacing.minHeight)
        .contentShape(.rect)
    }

    func rowAmount(
        change: Int,
        balance: Int?
    ) -> some View {
        VStack(alignment: .trailing, spacing: Spacing.xs) {
            AmountText(
                change,
                font: .size(.callout),
                sign: .plus,
                color: change > 0 ? Palette.accent : Palette.accentStrong
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)

            if let balance {
                Text("残り \(Yen.text(balance))")
                    .textFont(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(Palette.signed(balance, otherwise: Palette.subtext))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
    }
}

private extension AssetsOutlookSheet {
    func open(_ item: AssetsModel.OutlookItem) {
        switch item.source {
        case let .plan(id): onOpen(id)
        case let .recurring(id, _): onOpenRecurring(id)
        }

        dismiss()
    }

    func caption(
        on date: LocalDate,
        wallet: String?
    ) -> String {
        let days = BillText.days(until: date, today: model.output.today)

        guard let wallet else {
            return days
        }

        return "\(days) · \(wallet)"
    }
}
