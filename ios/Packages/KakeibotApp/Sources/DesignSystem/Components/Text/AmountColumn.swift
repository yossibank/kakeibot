import Core
import SwiftUI

public struct AmountColumn: View {
    let top: Item
    let middle: Item
    let bottom: Item?

    public init(
        _ top: Item,
        _ middle: Item,
        _ bottom: Item? = nil
    ) {
        self.top = top
        self.middle = middle
        self.bottom = bottom
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            column(.body)
            column(.subheadline)
            column(.footnote)
            column(.caption2)
        }
        .lineLimit(1)
    }
}

public extension AmountColumn {
    struct Item {
        let title: String
        let amount: String
        let color: Color

        public init(
            _ title: String,
            amount: String,
            color: Color = Palette.accentStrong
        ) {
            self.title = title
            self.amount = amount
            self.color = color
        }
    }
}

private extension AmountColumn {
    func column(_ size: FontSize) -> some View {
        VStack(spacing: 0) {
            row(top, size: size)

            Hairline()

            row(middle, size: size)

            if let bottom {
                Hairline()

                row(bottom, size: size)
            }
        }
    }

    func row(
        _ item: Item,
        size: FontSize
    ) -> some View {
        VStack(spacing: 0) {
            Text(item.title)
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)

            Text(item.amount)
                .displayFont(size, weight: .semibold)
                .monospacedDigit()
                .foregroundStyle(item.color)
                .privacySensitive()
        }
        .minimumScaleFactor(0.5)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    HStack(spacing: Spacing.l) {
        AmountColumn(
            .init("今日の支出", amount: Yen.text(3200)),
            .init("12月の支出", amount: Yen.text(45580)),
            .init("今月あといくら", amount: Yen.text(104_420))
        )

        AmountColumn(
            .init("今日の支出", amount: Yen.text(3_200_000)),
            .init("12月の支出", amount: Yen.text(12_345_678))
        )
    }
    .frame(width: 240, height: 138)
    .padding()
    .background(Palette.background)
}
