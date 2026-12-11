import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct BillRow<Moves: View>: View {
    @Environment(\.themeStyle.corner) private var corner

    let bill: CardBill
    let title: String
    let source: String?
    let today: LocalDate
    let style: Style
    let moves: Moves

    init(
        _ bill: CardBill,
        title: String,
        source: String?,
        today: LocalDate,
        style: Style,
        @ViewBuilder moves: () -> Moves
    ) {
        self.bill = bill
        self.title = title
        self.source = source
        self.today = today
        self.style = style
        self.moves = moves()
    }

    var body: some View {
        switch style {
        case .compact: compact
        case .detailed: detailed
        }
    }
}

extension BillRow {
    enum Style {
        case compact
        case detailed
    }
}

extension BillRow where Moves == EmptyView {
    init(
        _ bill: CardBill,
        title: String,
        source: String?,
        today: LocalDate,
        style: Style
    ) {
        self.init(
            bill,
            title: title,
            source: source,
            today: today,
            style: style
        ) {
            EmptyView()
        }
    }
}

private extension BillRow {
    var compact: some View {
        HStack(spacing: Spacing.m) {
            FlipDate(bill.date, isCompact: true)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.s) {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        titleText

                        sourceLine

                        if isShort {
                            shortageText
                        }
                    }

                    Spacer(minLength: 0)

                    amountAndStatus
                }

                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                        titleText

                        Spacer(minLength: 0)

                        amountText
                    }

                    sourceLine

                    BillStatus(bill: bill, today: today)

                    if isShort {
                        shortageText
                    }
                }
            }
        }
        .padding(.vertical, Spacing.m)
        .contentShape(.rect)
    }

    var detailed: some View {
        HStack(alignment: .top, spacing: Spacing.l) {
            FlipDate(bill.date)

            VStack(alignment: .leading, spacing: Spacing.s) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                        detailedTitle(showsStatus: false)

                        Spacer(minLength: 0)

                        amountAndStatus
                    }

                    HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                        detailedTitle(showsStatus: true)

                        Spacer(minLength: 0)

                        amountText
                    }
                }

                balanceBlock
            }
        }
        .padding(Spacing.m)
        .background(
            Palette.lit.opacity(.faint),
            in: .rect(cornerRadius: corner.radius(Radius.xl))
        )
        .contentShape(.rect)
    }

    var titleText: some View {
        Text(title)
            .textFont(.subheadline)
            .foregroundStyle(Palette.text)
            .sharedTextScale()
    }

    var sourceLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            Text(BillText.source(source))
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)

            Text("·")
                .foregroundStyle(Palette.subtext)

            Text(daysText)
                .foregroundStyle(Palette.accent)
                .fixedSize()
        }
        .textFont(.caption2)
    }

    var amountAndStatus: some View {
        VStack(alignment: .trailing, spacing: Spacing.xs) {
            amountText

            BillStatus(bill: bill, today: today)
        }
        .layoutPriority(1)
    }

    var amountText: some View {
        AmountText(
            bill.amount,
            font: .size(.headline),
            color: bill.isOpen ? Palette.accent : Palette.accentStrong
        )
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }

    var shortageText: some View {
        Text(BillText.shortage(bill.shortage))
            .textFont(.caption2)
            .monospacedDigit()
            .foregroundStyle(Palette.negative)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }

    var balanceBlock: some View {
        VStack(spacing: Spacing.xs) {
            HStack(alignment: .firstTextBaseline) {
                ViewThatFits(in: .horizontal) {
                    Text(BillText.outlook(of: source))
                    Text(BillText.outlook)
                }
                .textFont(.caption2, weight: .semibold)
                .tracking(1)
                .foregroundStyle(Palette.accent)
                .lineLimit(1)

                Spacer(minLength: 8)

                Text(daysText)
                    .textFont(.caption2, weight: .semibold)
                    .foregroundStyle(balanceColor)
                    .padding(.horizontal, Spacing.s)
                    .padding(.vertical, Spacing.xxs)
                    .background(Palette.lit.opacity(.subtle), in: .capsule)
                    .fixedSize()
            }

            VStack(spacing: Spacing.xs) {
                ledgerLine("引き落とし前", amount: bill.balanceBefore)
                ledgerLine("引き落とし", amount: -bill.amount)
            }

            VStack(spacing: Spacing.xxs) {
                ledgerRule
                ledgerRule
            }
            .padding(.vertical, Spacing.xxs)

            HStack(alignment: .firstTextBaseline) {
                Text(isShort ? "不足" : "引き落とし後")
                    .textFont(.caption, weight: .semibold)
                    .foregroundStyle(isShort ? Palette.negative : Palette.text)
                    .fixedSize()

                Spacer(minLength: 8)

                AmountText(
                    isShort ? bill.shortage : bill.balanceAfter,
                    font: .style(.headline, weight: .bold),
                    color: isShort ? Palette.negative : Palette.accentStrong
                )
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }
        }
        .padding(.top, Spacing.xs)
    }

    var ledgerRule: some View {
        Rectangle()
            .fill(Palette.outline)
            .frame(height: 0.75)
    }

    func ledgerLine(
        _ title: String,
        amount: Int
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
            Text(title)
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)
                .fixedSize()

            Line()
                .stroke(
                    Palette.outline,
                    style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [1, 4])
                )
                .frame(height: 1)
                .alignmentGuide(.firstTextBaseline) { $0.height + 3 }

            AmountText(amount, font: .style(.caption), color: Palette.text)
                .lineLimit(1)
                .fixedSize()
        }
    }

    func detailedTitle(showsStatus: Bool) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(title)
                .textFont(.subheadline)
                .foregroundStyle(Palette.text)
                .lineLimit(2)

            if let period = bill.period {
                ViewThatFits(in: .horizontal) {
                    Text("\(RecurringText.period(period)) の利用分")
                    Text(RecurringText.period(period))
                    Text("\(period.upperBound.monthDayText) 締め")
                }
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }

            if showsStatus {
                BillStatus(bill: bill, today: today)
                    .padding(.top, Spacing.xxs)
            }

            moves
        }
    }
}

private extension BillRow {
    var isShort: Bool {
        bill.shortage > 0 && !bill.isOpen
    }

    var balanceColor: Color {
        isShort ? Palette.negative : Palette.accent
    }

    var daysText: String {
        BillText.days(until: bill.date, today: today)
    }
}

private struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}
