import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct HomeRecurringSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let model: HomeModel
    private let onOpenRecurring: (Recurring.ID) -> Void

    public init(
        model: HomeModel,
        onOpenRecurring: @escaping (Recurring.ID) -> Void
    ) {
        self.model = model
        self.onOpenRecurring = onOpenRecurring
    }

    public var body: some View {
        VStack(spacing: Spacing.l) {
            header

            ScrollView {
                VStack(spacing: Spacing.l) {
                    summaryCard

                    timelineCard
                }
                .padding(.vertical, Spacing.s)
            }
            .scrollIndicators(.hidden)
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .padding(.horizontal, -20)
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.top, Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .backdrop()
    }
}

private extension HomeRecurringSheet {
    var header: some View {
        ZStack {
            SheetTitle("今月の固定費")

            HStack {
                RingButton(systemImage: "xmark") {
                    dismiss()
                }

                Spacer()
            }
        }
    }

    var summaryCard: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            Text(model.output.monthRangeText)
                .textFont(.caption2)
                .tracking(2)
                .foregroundStyle(Palette.accent)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("これから出ていく")
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)

                AmountText(
                    model.output.upcomingRecurringExpense,
                    font: .size(.largeTitle, weight: .bold),
                    color: Palette.accentStrong
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            }

            RatioBar(model.output.paidRecurringRatio, tint: Palette.accent)

            HStack(spacing: 0) {
                stat(
                    "支払った",
                    amount: model.output.paidRecurringExpense,
                    type: .expense
                )

                divider

                stat(
                    "支出の合計",
                    amount: model.output.recurringExpense,
                    type: .expense
                )

                divider

                stat(
                    "収入の合計",
                    amount: model.output.recurringIncome,
                    type: .income
                )
            }
        }
        .padding(Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    var divider: some View {
        Rectangle()
            .fill(Palette.hairline)
            .frame(width: 1, height: 28)
    }

    var timelineCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element) { index, item in
                if index == todayIndex {
                    todayMarker
                }

                VStack(spacing: 0) {
                    Button {
                        onOpenRecurring(item.recurring.id)
                    } label: {
                        row(item)
                    }
                    .buttonStyle(.plain)

                    if item.status == .missing {
                        recordButton(item)
                    }
                }
            }

            if todayIndex == items.count {
                todayMarker
            }
        }
        .padding(.vertical, Spacing.s)
        .card()
    }

    var todayMarker: some View {
        HStack(spacing: Spacing.s) {
            Rectangle()
                .fill(Palette.accent.opacity(.muted))
                .frame(height: 1)

            Text("今日 \(model.input.today.monthDayText)")
                .textFont(.caption2)
                .tracking(1)
                .foregroundStyle(Palette.accent)

            Rectangle()
                .fill(Palette.accent.opacity(.muted))
                .frame(height: 1)
        }
        .padding(.horizontal, Spacing.l)
        .padding(.vertical, Spacing.s)
    }

    func stat(
        _ title: String,
        amount: Int,
        type: Entry.Kind
    ) -> some View {
        VStack(spacing: Spacing.xs) {
            Text(title)
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)

            AmountText(amount, type: type, font: .style(.subheadline))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    func row(_ item: PeriodRecurring) -> some View {
        HStack(spacing: Spacing.m) {
            VStack(spacing: 0) {
                Text("\(item.date.day)")
                    .displayFont(.headline)
                    .monospacedDigit()
                    .foregroundStyle(Palette.text)

                Text(item.date.weekday.shortName)
                    .textFont(.caption2)
                    .foregroundStyle(item.date.tint ?? Palette.subtext)
            }
            .frame(width: 30)

            IconBadge(model.output.icon(of: item.recurring), size: 36)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(model.output.title(of: item.recurring))
                    .textFont(.subheadline)
                    .foregroundStyle(Palette.text)
                    .lineLimit(2)

                if let place = model.output.place(of: item.recurring) {
                    Text(place)
                        .textFont(.caption)
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: Spacing.xs) {
                AmountText(item.amount, type: item.recurring.type, font: .style(.subheadline))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                statusLabel(item)
            }

            DisclosureMark()
        }
        .padding(.horizontal, Spacing.l)
        .padding(.vertical, Spacing.m)
        .opacity(Self.opacity(of: item.status))
        .contentShape(.rect)
    }

    func recordButton(_ item: PeriodRecurring) -> some View {
        Button {
            model.perform {
                await $0.record(item)
            }
        } label: {
            Label("この日の分を記録", systemImage: "plus")
                .textFont(.caption)
                .foregroundStyle(Palette.accentStrong)
                .padding(.horizontal, Spacing.m)
                .frame(height: 30)
                .background(Palette.faint, in: Capsule())
                .overlay {
                    Capsule()
                        .stroke(Palette.accent.opacity(.muted), lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.m)
    }

    @ViewBuilder
    func statusLabel(_ item: PeriodRecurring) -> some View {
        switch item.status {
        case .done:
            Label("済み", systemImage: "checkmark")
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)

        case .upcoming:
            Text(BillText.days(until: item.date, today: model.input.today))
                .textFont(.caption2)
                .foregroundStyle(Palette.accent)

        case .missing:
            Label("記録がありません", systemImage: "exclamationmark.circle")
                .textFont(.caption2)
                .foregroundStyle(Palette.caution)
        }
    }
}

private extension HomeRecurringSheet {
    var items: [PeriodRecurring] {
        model.output.periodRecurrings
    }

    var todayIndex: Int {
        items.firstIndex { $0.date > model.input.today } ?? items.count
    }

    static func opacity(of status: PeriodRecurring.Status) -> Double {
        status == .done ? 0.5 : 1
    }
}
