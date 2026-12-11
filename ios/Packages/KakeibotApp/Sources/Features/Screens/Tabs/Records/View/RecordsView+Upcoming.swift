import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension RecordsView {
    func upcomingPlanCard(_ plan: RecordsModel.UpcomingPlan) -> some View {
        let isOpen = model.state.presented.isUpcomingOpen

        return VStack(spacing: 0) {
            Button {
                withAnimation(.snappy) {
                    model.toggleUpcoming()
                }
            } label: {
                planHeader(plan, isOpen: isOpen)
            }
            .buttonStyle(.plain)

            if isOpen {
                ForEach(plan.days) { day in
                    Rectangle()
                        .fill(Palette.hairline)
                        .frame(height: 1)

                    planDay(day)
                }
            }
        }
        .padding(.horizontal, Spacing.l)
        .frame(maxWidth: .infinity)
        .card(isDashed: true)
    }
}

private extension RecordsView {
    func planHeader(
        _ plan: RecordsModel.UpcomingPlan,
        isOpen: Bool
    ) -> some View {
        HStack(spacing: Spacing.m) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Spacing.m) {
                        planTitle(plan)

                        Spacer(minLength: 8)

                        planTotals(plan)
                    }

                    VStack(alignment: .leading, spacing: Spacing.s) {
                        planTitle(plan)

                        planTotals(plan)
                    }
                }

                Text(nextText(of: plan))
                    .textFont(.caption2)
                    .foregroundStyle(Palette.subtext)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                .sansFont(.footnote, weight: .semibold)
                .foregroundStyle(Palette.accent)
        }
        .padding(.vertical, Spacing.m)
        .contentShape(.rect)
    }

    func planTitle(_ plan: RecordsModel.UpcomingPlan) -> some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: "repeat")
                .sansFont(.footnote, weight: .medium)
                .foregroundStyle(Palette.accent)

            Text("予定の固定費")
                .textFont(.subheadline, weight: .semibold)
                .foregroundStyle(Palette.text)

            Text("\(plan.count) 件")
                .textFont(.caption2, weight: .semibold)
                .monospacedDigit()
                .foregroundStyle(Palette.accentStrong)
                .padding(.horizontal, Spacing.s)
                .padding(.vertical, Spacing.xxs)
                .background(Palette.lit.opacity(.subtle), in: .capsule)
        }
        .fixedSize()
    }

    func planTotals(_ plan: RecordsModel.UpcomingPlan) -> some View {
        Grid(alignment: .trailing, horizontalSpacing: Spacing.s, verticalSpacing: Spacing.xs) {
            if plan.expense > 0 {
                planTotal("支出", amount: plan.expense, type: .expense)
            }

            if plan.income > 0 {
                planTotal("収入", amount: plan.income, type: .income)
            }
        }
        .lineLimit(1)
        .fixedSize()
    }

    func planTotal(
        _ title: String,
        amount: Int,
        type: Entry.Kind
    ) -> some View {
        GridRow {
            Text(title)
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)

            AmountText(amount, type: type, font: .size(.subheadline, weight: .bold))
        }
    }

    func planDay(_ day: RecordsModel.UpcomingPlan.Day) -> some View {
        HStack(alignment: .top, spacing: Spacing.m) {
            VStack(spacing: 0) {
                Text("\(day.date.day)")
                    .displayFont(.title3)
                    .monospacedDigit()
                    .foregroundStyle(Palette.text)

                Text(day.date.weekday.shortName)
                    .textFont(.caption2)
                    .foregroundStyle(day.date.tint ?? Palette.subtext)
            }
            .frame(width: Self.planTileWidth)
            .padding(.vertical, Spacing.xs)
            .background(Palette.faint, in: planTileShape)
            .overlay {
                planTileShape
                    .strokeBorder(Palette.hairline, lineWidth: 1)
            }

            VStack(spacing: 0) {
                ForEach(day.recurrings, id: \.id) { recurring in
                    Button {
                        onOpenRecurring(recurring.id)
                    } label: {
                        planRow(recurring, on: day.date)
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(minHeight: Self.planTileHeight)
        }
        .padding(.vertical, Spacing.s)
    }

    func planRow(
        _ recurring: Recurring,
        on date: LocalDate
    ) -> some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: recurring.type == .transfer ? "arrow.left.arrow.right" : "repeat")
                .sansFont(.caption2, weight: .medium)
                .foregroundStyle(Palette.accent)
                .frame(width: 16)

            Text(model.output.title(of: recurring))
                .textFont(.subheadline)
                .foregroundStyle(Palette.text)
                .lineLimit(2)

            Spacer(minLength: 8)

            AmountText(
                model.output.amount(of: recurring, on: date),
                type: recurring.type,
                font: .size(.subheadline)
            )
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .layoutPriority(1)

            DisclosureMark()
        }
        .frame(minHeight: 32)
        .contentShape(.rect)
    }
}

private extension RecordsView {
    static let planTileWidth: CGFloat = 44
    static let planTileHeight: CGFloat = 48

    var planTileShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.m)
    }

    func nextText(of plan: RecordsModel.UpcomingPlan) -> String {
        guard
            let day = plan.days.first,
            let recurring = day.recurrings.first
        else {
            return ""
        }

        let next = "次は \(PeriodText.weekdayDate(day.date)) \(model.output.title(of: recurring))"

        guard plan.transferCount > 0 else {
            return next
        }

        return "\(next)・振替 \(plan.transferCount) 件"
    }
}
