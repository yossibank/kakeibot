import Core
import SwiftUI

public struct EntryRow: View {
    @Environment(\.themeStyle.rowSpacing) private var rowSpacing

    let icon: Icon?
    let title: String
    let tag: String?
    let detail: String?
    let route: Route?
    let amount: Int
    let type: Entry.Kind
    let isRecurring: Bool
    let refund: Refund?

    public init(
        icon: Icon?,
        title: String,
        tag: String? = nil,
        detail: String?,
        route: Route? = nil,
        amount: Int,
        type: Entry.Kind,
        isRecurring: Bool = false,
        refund: Refund? = nil
    ) {
        self.icon = icon
        self.title = title
        self.tag = tag
        self.detail = detail
        self.route = route
        self.amount = amount
        self.type = type
        self.isRecurring = isRecurring
        self.refund = refund
    }

    public var body: some View {
        HStack(spacing: Spacing.m) {
            leadingIcon

            texts
                .padding(.vertical, rowSpacing.padding)

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: Spacing.xxs) {
                AmountText(amount, type: type, font: .size(.callout))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)

                if let refund {
                    Text("払った額 \(Yen.text(refund.paidAmount))")
                        .textFont(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            .layoutPriority(2)
        }
        .frame(minHeight: rowSpacing.minHeight)
        .contentShape(.rect)
    }
}

public extension EntryRow {
    struct Route: Equatable, Sendable {
        public let source: String
        public let destination: String

        public init(
            source: String,
            destination: String
        ) {
            self.source = source
            self.destination = destination
        }
    }

    struct Refund: Equatable, Sendable {
        public let text: String
        public let isPending: Bool
        public let paidAmount: Int

        public init(
            text: String,
            isPending: Bool,
            paidAmount: Int
        ) {
            self.text = text
            self.isPending = isPending
            self.paidAmount = paidAmount
        }
    }
}

private extension EntryRow {
    @ViewBuilder
    var leadingIcon: some View {
        if icon == nil,
           type == .transfer {
            Image(systemName: "arrow.left.arrow.right")
                .sansFont(.footnote, weight: .light)
                .foregroundStyle(Palette.accent)
                .frame(width: 28, height: 28)
        } else if let icon {
            IconBadge(icon, size: 28)
        } else {
            Color.clear
                .frame(width: 28, height: 28)
        }
    }

    var texts: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                Text(title)
                    .textFont(.subheadline)
                    .foregroundStyle(Palette.text)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)

                if isRecurring {
                    Image(systemName: "repeat")
                        .sansFont(.caption2, weight: .semibold)
                        .foregroundStyle(Palette.accent.opacity(.strong))
                }
            }

            details

            if let refund {
                RefundTag(refund.text, isPending: refund.isPending)
            }

            if let route {
                EntryRouteLine(source: route.source, destination: route.destination)
            }
        }
    }

    @ViewBuilder
    var details: some View {
        if let tag {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.s) {
                    tagCard(tag)

                    if let detail {
                        detailText(detail)
                            .fixedSize()
                    }
                }

                VStack(alignment: .leading, spacing: Spacing.xs) {
                    if let detail {
                        detailText(detail)
                    }

                    tagCard(tag)
                }
            }
        } else if let detail {
            detailText(detail)
        }
    }

    func tagCard(_ tag: String) -> some View {
        TagCard(tag, size: .small)
            .sharesTextScale(id: tag)
    }

    func detailText(_ detail: String) -> some View {
        Text(detail)
            .textFont(.caption)
            .foregroundStyle(Palette.subtext)
            .lineLimit(1)
            .truncationMode(.tail)
            .minimumScaleFactor(0.8)
    }
}

#Preview {
    let now = Date()

    let food = Icon(
        emoji: nil,
        text: nil,
        glyph: .food,
        color: "#E07A5F",
        createdAt: now,
        updatedAt: now
    )

    let salary = Icon(
        emoji: nil,
        text: nil,
        glyph: .salary,
        color: "#2A9D8F",
        createdAt: now,
        updatedAt: now
    )

    let route = EntryRow.Route(source: "三井住友銀行 普通預金", destination: "楽天ペイ チャージ用")

    VStack(spacing: 0) {
        EntryRow(
            icon: food,
            title: "同僚と駅前の新しいイタリアンでランチ。パスタとサラダのセット",
            tag: "昼ごはん",
            detail: "食費・財布",
            amount: 980,
            type: .expense
        )

        EntryRow(
            icon: salary,
            title: "給料",
            detail: "銀行",
            amount: 250_000,
            type: .income,
            isRecurring: true
        )

        EntryRow(
            icon: nil,
            title: "振替",
            detail: nil,
            route: route,
            amount: 20000,
            type: .transfer
        )

        EntryRow(
            icon: nil,
            title: "その他",
            detail: nil,
            amount: 120,
            type: .expense
        )
    }
    .padding()
    .background(Palette.background)
}
